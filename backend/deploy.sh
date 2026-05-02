#!/usr/bin/env bash
# Deploy Doc2Form backend на Ubuntu VM в Яндекс Облаке.
# Использование:
#   ./deploy.sh -k ~/.ssh/yc_id_rsa -h 51.250.X.Y [-u ubuntu] [-p 8000]
#
# Скрипт идемпотентен: при повторном запуске обновит код и перезапустит сервис.
# На VM ставит: python3-venv, redis-server, tesseract-ocr (+rus/eng), сборочные хедеры.
# Деплоит код в /opt/doc2form-backend, поднимает systemd-юнит doc2form-backend.service.
set -euo pipefail

SSH_KEY=""
HOST=""
SSH_USER="ubuntu"
PORT="8000"

usage() {
    echo "usage: $0 -k <ssh_key_path> -h <host_ip> [-u <ssh_user>] [-p <backend_port>]" >&2
    exit 2
}

while getopts "k:h:u:p:" opt; do
    case "$opt" in
        k) SSH_KEY="$OPTARG" ;;
        h) HOST="$OPTARG" ;;
        u) SSH_USER="$OPTARG" ;;
        p) PORT="$OPTARG" ;;
        *) usage ;;
    esac
done

[[ -z "$SSH_KEY" || -z "$HOST" ]] && usage
[[ -f "$SSH_KEY" ]] || { echo "SSH key not found: $SSH_KEY" >&2; exit 1; }

REMOTE="${SSH_USER}@${HOST}"
REMOTE_DIR="/opt/doc2form-backend"
SERVICE="doc2form-backend"

SSH_OPTS=(-i "$SSH_KEY" -o StrictHostKeyChecking=accept-new -o ConnectTimeout=10)
RSYNC_SSH="ssh ${SSH_OPTS[*]}"

run_remote() {
    ssh "${SSH_OPTS[@]}" "$REMOTE" "bash -se" "$@"
}

cd "$(dirname "$0")"

echo "[deploy] === preflight ==="
ssh "${SSH_OPTS[@]}" -o BatchMode=yes "$REMOTE" "echo connected as \$(whoami) on \$(uname -a)" \
    || { echo "ssh check failed" >&2; exit 1; }

echo "[deploy] === installing system packages ==="
run_remote <<'REMOTE_INSTALL'
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo apt-get install -y --no-install-recommends \
    python3 python3-venv python3-pip \
    build-essential \
    redis-server \
    tesseract-ocr tesseract-ocr-rus tesseract-ocr-eng \
    rsync curl ca-certificates
sudo systemctl enable --now redis-server.service
REMOTE_INSTALL

echo "[deploy] === preparing target directory ==="
run_remote <<REMOTE_MKDIR
set -euxo pipefail
sudo mkdir -p ${REMOTE_DIR}
sudo chown -R ${SSH_USER}:${SSH_USER} ${REMOTE_DIR}
REMOTE_MKDIR

echo "[deploy] === uploading code (rsync) ==="
rsync -az --delete \
    --exclude '.venv/' \
    --exclude '.venv-*/' \
    --exclude 'data/' \
    --exclude '__pycache__/' \
    --exclude '*.pyc' \
    --exclude '.pytest_cache/' \
    --exclude '.git/' \
    --exclude '.idea/' \
    --exclude '.vscode/' \
    --exclude 'tests/' \
    -e "ssh ${SSH_OPTS[*]}" \
    ./ "${REMOTE}:${REMOTE_DIR}/"

echo "[deploy] === venv + dependencies ==="
run_remote <<REMOTE_VENV
set -euxo pipefail
cd ${REMOTE_DIR}
if [[ ! -d .venv ]]; then
    python3 -m venv .venv
fi
.venv/bin/pip install --upgrade pip wheel
.venv/bin/pip install -r requirements.txt
mkdir -p data/uploads
REMOTE_VENV

echo "[deploy] === systemd unit ==="
run_remote <<REMOTE_UNIT
set -euxo pipefail
sudo tee /etc/systemd/system/${SERVICE}.service > /dev/null <<'UNIT'
[Unit]
Description=Doc2Form backend
After=network.target redis-server.service
Requires=redis-server.service

[Service]
Type=simple
User=${SSH_USER}
WorkingDirectory=${REMOTE_DIR}
EnvironmentFile=-${REMOTE_DIR}/.env
ExecStart=${REMOTE_DIR}/.venv/bin/uvicorn app.main:app --host 0.0.0.0 --port ${PORT}
Restart=on-failure
RestartSec=3
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable ${SERVICE}.service
sudo systemctl restart ${SERVICE}.service
REMOTE_UNIT

echo "[deploy] === health check ==="
sleep 3
run_remote <<REMOTE_HEALTH
set -euxo pipefail
sudo systemctl is-active --quiet ${SERVICE}.service || { sudo journalctl -u ${SERVICE} -n 50 --no-pager; exit 1; }
curl -sf http://127.0.0.1:${PORT}/health
echo
REMOTE_HEALTH

echo ""
echo "[deploy] === DONE ==="
echo "  Swagger:  http://${HOST}:${PORT}/docs"
echo "  Health:   http://${HOST}:${PORT}/health"
echo "  Logs:     ssh -i ${SSH_KEY} ${REMOTE} 'sudo journalctl -u ${SERVICE} -f'"
echo "  Restart:  ssh -i ${SSH_KEY} ${REMOTE} 'sudo systemctl restart ${SERVICE}'"
echo ""
echo "  ⚠ Не забудь открыть порт ${PORT}/tcp в Security Group VM в Яндекс.Облаке"
echo "    (UI: Compute Cloud → instance → Group → правила входящего трафика)."
