from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    redis_url: str = "redis://localhost:6379/0"
    database_url: str = "sqlite:///./data/app.db"
    session_ttl_days: int = 7
    upload_dir: str = "./data/uploads"
    max_upload_mb: int = 20
    ocr_backend: str = "tesseract"  # tesseract | mock
    ocr_languages: str = "rus+eng"
    ocr_pdf_dpi: int = 300
    ocr_psm: int = 6           # 6 = единый блок текста; для одиночной строки — 7, для авто — 3
    ocr_oem: int = 1           # 1 = LSTM-only (нейросетевой движок tesseract 4/5)
    ocr_min_side_px: int = 1600  # апскейл, если короткая сторона меньше — у tesseract плывёт точность на мелком тексте

    # LLM (OpenRouter)
    llm_backend: str = "openrouter"  # mock | openrouter
    # ВНИМАНИЕ: ключ зашит в коде по требованию (учебный MVP). Перед публикацией ротировать.
    openrouter_api_key: str = "REPLACE_ME"
    openrouter_base_url: str = "https://openrouter.ai/api/v1"
    openrouter_model: str = "anthropic/claude-haiku-4.5"
    llm_timeout_s: float = 60.0
    # max_tokens явно ограничивает резерв кредитов на OpenRouter. Без этого OpenRouter
    # резервирует max output модели (~64K у Sonnet/Haiku) и быстро упирается в лимит.
    llm_parser_max_tokens: int = 8916      # парсер возвращает маленький JSON со списком полей
    llm_mapper_max_tokens: int = 16384     # маппер возвращает <w:body> — может быть жирным

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
