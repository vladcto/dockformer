"""Тесты парсера полей: фиксированный Mock + LLM-вариант с замоканным OpenRouter."""
from __future__ import annotations

import json

import httpx
import pytest

from app.services.llm import LLMError, OpenRouterClient
from app.services.parser import MockLLMParser, OpenRouterParser


def _client(response_content: str | dict | None = None, *, status_code: int = 200) -> OpenRouterClient:
    captured: dict = {}

    def handler(request: httpx.Request) -> httpx.Response:
        captured["body"] = json.loads(request.content.decode())
        if response_content is None:
            content = json.dumps({"fields": []})
        elif isinstance(response_content, dict):
            content = json.dumps(response_content)
        else:
            content = response_content
        return httpx.Response(
            status_code,
            json={"choices": [{"message": {"content": content}}]},
        )

    client = OpenRouterClient(api_key="test-key", transport=httpx.MockTransport(handler))
    client._captured = captured  # type: ignore[attr-defined]
    return client


def test_mock_parser_returns_fixed_six_fields_for_any_input():
    parser = MockLLMParser()
    fields_a = parser.parse("anything")
    fields_b = parser.parse("")
    keys_a = [f.key for f in fields_a]
    assert keys_a == [f.key for f in fields_b]
    assert keys_a == ["ФИО", "Дата рождения", "Серия и номер", "Адрес", "Телефон", "Email"]
    assert fields_a[0].value == "Иванов Иван Иванович"


def test_openrouter_parser_happy_path():
    client = _client({"fields": [
        {"key": "ФИО", "value": "Петров П. П."},
        {"key": "Адрес", "value": "Санкт-Петербург"},
    ]})
    parser = OpenRouterParser(client)
    out = parser.parse("OCR text")

    assert [(f.key, f.value) for f in out] == [
        ("ФИО", "Петров П. П."),
        ("Адрес", "Санкт-Петербург"),
    ]
    body = client._captured["body"]  # type: ignore[attr-defined]
    assert body["messages"][1]["content"] == "OCR text"
    assert "fields" in body["messages"][0]["content"]


def test_openrouter_parser_empty_input_skips_call():
    # Любой запрос упадёт — но мы туда и не должны идти.
    def handler(_):
        raise AssertionError("client should not be called for empty text")

    parser = OpenRouterParser(
        OpenRouterClient(api_key="test-key", transport=httpx.MockTransport(handler))
    )
    assert parser.parse("   ") == []


def test_openrouter_parser_filters_garbage_items():
    client = _client({"fields": [
        {"key": "ФИО", "value": "Иванов"},
        {"key": "", "value": "skip-empty-key"},
        {"key": "X", "value": ""},
        "not-an-object",
        {"key": 42, "value": "wrong type"},
    ]})
    out = OpenRouterParser(client).parse("text")
    assert [(f.key, f.value) for f in out] == [("ФИО", "Иванов")]


def test_openrouter_parser_missing_fields_key_raises():
    client = _client({"oops": []})
    with pytest.raises(LLMError, match="missing 'fields'"):
        OpenRouterParser(client).parse("text")


def test_openrouter_parser_invalid_json_raises():
    client = _client("not json")
    with pytest.raises(LLMError):
        OpenRouterParser(client).parse("text")


def test_openrouter_parser_empty_fields_returns_empty_list():
    client = _client({"fields": []})
    assert OpenRouterParser(client).parse("text") == []
