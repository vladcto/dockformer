# Doc2Form Backend

MVP-бэкенд для приложения Doc2Form. FastAPI + SQLite + Redis. Реализует все ручки из `SPEC.md` §3.4.

## Запуск локально (без docker)

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
# нужен запущенный redis на localhost:6379
cp .env.example .env
uvicorn app.main:app --reload
```

Swagger UI: http://localhost:8000/docs

## Запуск в docker (когда установлен)

```bash
docker compose up --build
```

Поднимет два контейнера: `backend` (порт 8000) и `redis`. SQLite-файл и загрузки персистятся в `./data`.

## Описание образа (для проверки)

- Базовый образ: `python:3.12-slim`.
- Single-stage, всё ставится через `pip install -r requirements.txt` (FastAPI, SQLAlchemy, Redis-клиент, python-docx, passlib/bcrypt).
- Содержимое: `/app/app/...` (приложение) + `/app/data/...` (создаётся на старте под БД и загрузки, монтируется томом в compose).
- Порт 8000, запуск через `uvicorn app.main:app`.
- Сопровождение в compose-файле: сервис `redis` (`redis:7-alpine`) с собственным volume для durability.

## Архитектура

```
app/
  main.py          FastAPI app + init_db() на startup
  config.py        env-настройки (pydantic-settings)
  db.py            SQLAlchemy engine + SessionLocal
  models.py        User, Document, Field
  schemas.py       Pydantic-схемы под SPEC §3.4
  deps.py          get_current_user (Bearer → Redis lookup)
  redis_client.py  session:{token} → user_id
  security.py      bcrypt, токены secrets.token_urlsafe
  storage.py       сохранение/удаление файлов (./data/uploads/{uid}/{doc}/...)
  routers/         auth, me, documents, forms
  services/        ocr (mock), parser (mock), docx_filler (python-docx)
```

## OCR и LLM

Два независимых бэкенда, переключаются через env:

| Сервис | env | значения | дефолт |
|---|---|---|---|
| OCR | `OCR_BACKEND` | `tesseract` / `mock` | `tesseract` |
| LLM (парсер полей + маппер шаблонов) | `LLM_BACKEND` | `openrouter` / `mock` | `mock` |

В mock-режиме MockOCR + MockLLMParser + MockFieldMapper согласованы: OCR возвращает фиксированный текст с шестью полями, парсер — те же шесть полей, маппер делает exact-match. Поэтому смок-flow и тесты работают без сети.

В live-режиме (`LLM_BACKEND=openrouter`):
- **Парсер** (`services/parser.py::OpenRouterParser`) — LLM получает OCR-текст и возвращает только однозначные поля (без выдумывания).
- **Маппер** (`services/field_mapper.py::OpenRouterFieldMapper`) — для каждого `{{плейсхолдера}}` шаблона LLM выбирает значение из пула полей, учитывая синонимы и разные написания (рус/eng/транслит).

Используется модель `anthropic/claude-sonnet-4.5` через OpenRouter (OpenAI-совместимый API).

> ⚠️ **API_KEY OpenRouter сейчас зашит в коде** (`app/config.py::Settings.openrouter_api_key`) — это требование учебного MVP. Перед публикацией репозитория ключ обязательно ротировать. Можно переопределить env-переменной `OPENROUTER_API_KEY=...` без правки кода.

TODO: OCR заменить на HuggingFace-модель. Точки подмены — `get_ocr()`, `get_parser()`, `get_field_mapper()`.

## Smoke-flow через Swagger

1. `POST /auth/register` с `{email, password}` → копируем `token` из ответа.
2. В Swagger жмём «Authorize» → вставляем `<token>` (без слова Bearer; HTTPBearer уже в схеме).
3. `POST /documents` загружаем jpg/png/pdf → `{id, status:"processing"}`.
4. Ждём ~2-3 сек, `GET /documents/{id}` → `status:"success"` и список полей из MockOCR.
5. `PUT /documents/{id}` с правкой `{name, fields}` → 200.
6. `POST /forms/fill` с `.docx` (содержит `{{ФИО}}`) и `documentIds=[id]` → `FillResult` + `fileBase64`.
7. `DELETE /documents/{id}` → 204.

## Контракт API

| Method | Path | Auth |
|---|---|---|
| POST | `/auth/register` | — |
| POST | `/auth/login` | — |
| POST | `/auth/forgot-password` | — |
| GET | `/me` | Bearer |
| POST | `/documents` | Bearer (multipart `file`) |
| GET | `/documents` | Bearer |
| GET | `/documents/{id}` | Bearer |
| PUT | `/documents/{id}` | Bearer |
| DELETE | `/documents/{id}` | Bearer |
| POST | `/forms/fill` | Bearer (multipart `template` + `documentIds`) |

`/forms/fill` возвращает JSON с `fileBase64` (упрощение — спека разрешает выбор бэкенда).

## Замечания по MVP

- Без миграций: `Base.metadata.create_all()` на старте.
- `forgot-password` не шлёт письма, отвечает 204.
- Нет logout-эндпоинта: токен инвалидируется по TTL (см. `SESSION_TTL_DAYS`).
- Никаких очередей — фоновая обработка через `asyncio.create_task`.
