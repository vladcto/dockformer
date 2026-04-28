import os
import tempfile

import fakeredis
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker


@pytest.fixture
def tmp_data_dir(monkeypatch):
    """Изолируем БД и uploads в temp-директорию на каждый тест."""
    tmp = tempfile.mkdtemp(prefix="doc2form_test_")
    db_path = os.path.join(tmp, "test.db")
    upload_dir = os.path.join(tmp, "uploads")
    os.makedirs(upload_dir, exist_ok=True)

    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_path}")
    monkeypatch.setenv("UPLOAD_DIR", upload_dir)
    monkeypatch.setenv("MAX_UPLOAD_MB", "20")
    monkeypatch.setenv("OCR_BACKEND", "mock")
    monkeypatch.setenv("LLM_BACKEND", "mock")
    yield tmp


@pytest.fixture
def client(tmp_data_dir, monkeypatch):
    """Полностью изолированный FastAPI-клиент: своя БД, fake-redis, свежие модули."""
    # Свежие настройки и движок БД с учётом env из tmp_data_dir.
    from app import config as config_mod
    config_mod.settings = config_mod.Settings()

    from app import db as db_mod
    engine = create_engine(
        config_mod.settings.database_url,
        connect_args={"check_same_thread": False},
    )
    db_mod.engine = engine
    db_mod.SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)

    from app import models  # noqa: F401  — регистрация моделей
    db_mod.Base.metadata.create_all(bind=engine)

    # Подменяем Redis на fake.
    from app import redis_client as rc
    fake = fakeredis.FakeRedis(decode_responses=True)
    monkeypatch.setattr(rc, "_client", fake, raising=False)
    monkeypatch.setattr(rc, "get_redis", lambda: fake)

    from app.main import app
    # Не пускаем on_startup пересоздавать движок поверх нашего.
    app.router.on_startup.clear()

    with TestClient(app) as c:
        yield c


@pytest.fixture
def auth_headers(client):
    resp = client.post(
        "/auth/register",
        json={"email": "user@example.com", "password": "pass1234"},
    )
    assert resp.status_code == 200, resp.text
    token = resp.json()["token"]
    return {"Authorization": f"Bearer {token}"}
