"""Извлечение полей из OCR-текста.

Mock-реализация возвращает фиксированный список, согласованный с MockOCR.
OpenRouterParser шлёт OCR-текст в LLM и просит вернуть JSON {"fields":[...]}
с однозначно присутствующими полями (без выдумывания).
"""
from __future__ import annotations

from dataclasses import dataclass
import logging
from typing import Protocol

from .. import config as _config
from .llm import LLMError, OpenRouterClient

logger = logging.getLogger(__name__)


@dataclass
class ParsedField:
    key: str
    value: str


class Parser(Protocol):
    def parse(self, text: str) -> list[ParsedField]: ...


# Слив с MockOCR (см. backend/app/services/ocr.py::MockOCR.run).
_MOCK_FIELDS: list[ParsedField] = [
    ParsedField("ФИО", "Иванов Иван Иванович"),
    ParsedField("Дата рождения", "01.01.1990"),
    ParsedField("Серия и номер", "1234 567890"),
    ParsedField("Адрес", "г. Москва, ул. Ленина, д. 1"),
    ParsedField("Телефон", "+7 999 123-45-67"),
    ParsedField("Email", "ivanov@example.com"),
]


class MockLLMParser:
    """Детерминированный stub. Игнорирует вход — всегда тот же набор."""

    def parse(self, text: str) -> list[ParsedField]:
        return list(_MOCK_FIELDS)


_PARSER_SYSTEM_PROMPT = (
    "Ты извлекаешь структурированные поля из OCR-текста документа.\n"
    "Верни строго JSON-объект вида {\"fields\":[{\"key\":\"...\",\"value\":\"...\"}]}.\n"
    "Включай ТОЛЬКО те поля, значения которых однозначно присутствуют в тексте.\n"
    "Не выдумывай данных. Не нормализуй и не переписывай значения.\n"
    "Ключ — короткое русское название поля (ФИО, Дата рождения, Серия и номер, Адрес, Телефон, Email и т.п.).\n"
    "Если ничего извлечь нельзя — верни {\"fields\":[]}."
)


class OpenRouterParser:
    def __init__(self, client: OpenRouterClient) -> None:
        self._client = client

    def parse(self, text: str) -> list[ParsedField]:
        if not text.strip():
            return []
        payload = self._client.complete_json(
            system=_PARSER_SYSTEM_PROMPT,
            user=text,
            max_tokens=_config.settings.llm_parser_max_tokens,
        )
        raw = payload.get("fields")
        if not isinstance(raw, list):
            raise LLMError(f"parser: response missing 'fields' list, got {type(raw).__name__}")

        out: list[ParsedField] = []
        for item in raw:
            if not isinstance(item, dict):
                continue
            key = item.get("key")
            value = item.get("value")
            if not isinstance(key, str) or not isinstance(value, str):
                continue
            key = key.strip()
            value = value.strip()
            if key and value:
                out.append(ParsedField(key=key, value=value))
        return out


def get_parser() -> Parser:
    backend = _config.settings.llm_backend.lower()
    if backend == "openrouter":
        s = _config.settings
        return OpenRouterParser(
            OpenRouterClient(
                api_key=s.openrouter_api_key,
                base_url=s.openrouter_base_url,
                model=s.openrouter_model,
                timeout=s.llm_timeout_s,
            )
        )
    return MockLLMParser()
