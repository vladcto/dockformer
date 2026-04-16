#!/usr/bin/env bash
# Локальный запуск Doc2Form backend.
# Поднимает Redis (если ещё не запущен) и uvicorn на 0.0.0.0:8000.
# Ctrl+C — корректно гасит обоих, причём Redis трогает только если запустил его сам.
set -euo pipefail

cd "$(dirname "$0")"

PORT="${PORT:-8000}"
HOST="${HOST:-0.0.0.0}"
PY="${PY:-python3.13}"
VENV=".venv"

REDIS_STARTED_BY_US=0
REDIS_PID=""
UVICORN_PID=""

cleanup() {
    trap - INT TERM EXIT
    echo ""
    echo "[run.sh] shutting down..."
    if [[ -n "$UVICORN_PID" ]] && kill -0 "$UVICORN_PID" 2>/dev/null; then
        kill "$UVICORN_PID" 2>/dev/null || true
        wait "$UVICORN_PID" 2>/dev/null || true
    fi
    if [[ "$REDIS_STARTED_BY_US" -eq 1 ]] && [[ -n "$REDIS_PID" ]] && kill -0 "$REDIS_PID" 2>/dev/null; then
        echo "[run.sh] stopping redis (pid $REDIS_PID, started by this script)"
        redis-cli -p 6379 shutdown nosave >/dev/null 2>&1 || kill "$REDIS_PID" 2>/dev/null || true
        wait "$REDIS_PID" 2>/dev/null || true
    elif [[ "$REDIS_STARTED_BY_US" -eq 0 ]]; then
        echo "[run.sh] redis was already running before — leaving it alone"
    fi
    echo "[run.sh] bye"
}
trap cleanup INT TERM EXIT

# --- venv + deps ---
if [[ ! -d "$VENV" ]]; then
    echo "[run.sh] creating venv ($PY)"
    "$PY" -m venv "$VENV"
fi
# shellcheck disable=SC1091
source "$VENV/bin/activate"

if [[ requirements.txt -nt "$VENV/.deps_installed" ]]; then
    echo "[run.sh] installing/updating dependencies"
    pip install -q -r requirements.txt
    touch "$VENV/.deps_installed"
fi

# --- redis ---
if redis-cli -p 6379 ping >/dev/null 2>&1; then
    echo "[run.sh] redis already running on :6379 — reusing"
else
    echo "[run.sh] starting redis on :6379"
    mkdir -p data
    LC_ALL=C redis-server --daemonize no --port 6379 --save "" --appendonly no \
        --logfile data/redis.log >/dev/null 2>&1 &
    REDIS_PID=$!
    REDIS_STARTED_BY_US=1
    # ждём готовности
    for _ in {1..30}; do
        if redis-cli -p 6379 ping >/dev/null 2>&1; then break; fi
        sleep 0.1
    done
    if ! redis-cli -p 6379 ping >/dev/null 2>&1; then
        echo "[run.sh] redis failed to start, see data/redis.log" >&2
        exit 1
    fi
fi

# --- LAN-адрес для мобилки ---
LAN_IP="$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "127.0.0.1")"
echo ""
echo "[run.sh] === connection hints ==="
echo "  Swagger UI:           http://localhost:$PORT/docs"
echo "  iOS Simulator:        http://localhost:$PORT"
echo "  Android emulator:     http://10.0.2.2:$PORT"
echo "  Physical device:      http://$LAN_IP:$PORT  (Mac должен быть в той же Wi-Fi сети)"
echo "[run.sh] ========================"
echo ""

# --- uvicorn ---
uvicorn app.main:app --host "$HOST" --port "$PORT" --reload &
UVICORN_PID=$!
wait "$UVICORN_PID"
