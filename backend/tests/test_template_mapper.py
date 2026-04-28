"""Тесты smart-template-маппера: Mock + OpenRouter (с замоканной сетью)."""
from __future__ import annotations

import io
import json

import httpx
import pytest
from docx import Document as DocxDocument

from app.services.docx_filler import extract_body_xml, read_document_xml
from app.services.llm import LLMError, OpenRouterClient
from app.services.parser import ParsedField
from app.services.template_mapper import (
    MockTemplateMapper,
    OpenRouterTemplateMapper,
)


def _docx_with(paragraphs: list[str]) -> bytes:
    doc = DocxDocument()
    for p in paragraphs:
        doc.add_paragraph(p)
    buf = io.BytesIO()
    doc.save(buf)
    return buf.getvalue()


def _client(response_payload) -> OpenRouterClient:
    captured: dict = {}

    def handler(request: httpx.Request) -> httpx.Response:
        captured["body"] = json.loads(request.content.decode())
        if isinstance(response_payload, str):
            content = response_payload
        else:
            content = json.dumps(response_payload, ensure_ascii=False)
        return httpx.Response(200, json={"choices": [{"message": {"content": content}}]})

    client = OpenRouterClient(api_key="test-key", transport=httpx.MockTransport(handler))
    client._captured = captured  # type: ignore[attr-defined]
    return client


# ---------- Mock ----------


def test_mock_mapper_substitutes_known_placeholders():
    template = _docx_with(["Имя: {{ФИО}}", "Адрес: {{Адрес}}", "Кошка: {{Питомец}}"])
    pool = [ParsedField("ФИО", "Иванов И.И."), ParsedField("Адрес", "Москва")]

    result = MockTemplateMapper().fill(template, pool)
    assert result.filled == 2
    assert result.missing == ["Питомец"]

    out = DocxDocument(io.BytesIO(result.file_bytes))
    text = "\n".join(p.text for p in out.paragraphs)
    assert "Иванов И.И." in text
    assert "Москва" in text
    assert "{{Питомец}}" in text


def test_mock_mapper_no_pool_returns_template_unchanged_byte_for_byte_through_python_docx():
    template = _docx_with(["Hello {{X}}"])
    result = MockTemplateMapper().fill(template, [])
    assert result.filled == 0
    assert result.missing == ["X"]
    out = DocxDocument(io.BytesIO(result.file_bytes))
    assert out.paragraphs[0].text == "Hello {{X}}"


# ---------- OpenRouter ----------


def test_openrouter_mapper_happy_path_replaces_body():
    template = _docx_with(["Имя: ______", "Адрес: ______"])
    document_xml = read_document_xml(template)
    body = extract_body_xml(document_xml)

    new_body = body.replace("Имя: ", "Имя: Иванов И.И. ").replace("Адрес: ", "Адрес: Москва ")
    client = _client({
        "body_xml": new_body,
        "filled": 2,
        "missing": [],
    })

    pool = [ParsedField("ФИО", "Иванов И.И."), ParsedField("Адрес", "Москва")]
    result = OpenRouterTemplateMapper(client).fill(template, pool)

    assert result.filled == 2
    assert result.missing == []
    out = DocxDocument(io.BytesIO(result.file_bytes))
    full = "\n".join(p.text for p in out.paragraphs)
    assert "Иванов И.И." in full
    assert "Москва" in full

    # Промпт включает body_xml целиком и пул
    user_msg = client._captured["body"]["messages"][1]["content"]  # type: ignore[attr-defined]
    assert "<w:body" in user_msg
    assert "ФИО: Иванов И.И." in user_msg


def test_openrouter_mapper_missing_field_passed_through():
    template = _docx_with(["Хочу: ______"])
    body = extract_body_xml(read_document_xml(template))

    client = _client({
        "body_xml": body,  # без изменений
        "filled": 0,
        "missing": ["должность арендатора"],
    })
    result = OpenRouterTemplateMapper(client).fill(template, [ParsedField("X", "Y")])
    assert result.filled == 0
    assert result.missing == ["должность арендатора"]


def test_openrouter_mapper_empty_pool_short_circuits():
    def handler(_):
        raise AssertionError("should not call LLM with empty pool")

    mapper = OpenRouterTemplateMapper(
        OpenRouterClient(api_key="test-key", transport=httpx.MockTransport(handler))
    )
    template = _docx_with(["Hello"])
    result = mapper.fill(template, [])
    assert result.file_bytes == template
    assert result.filled == 0
    assert result.missing == []


def test_openrouter_mapper_rejects_malformed_body_xml():
    template = _docx_with(["Hello"])
    client = _client({"body_xml": "not a body", "filled": 0, "missing": []})
    with pytest.raises(LLMError, match="malformed"):
        OpenRouterTemplateMapper(client).fill(template, [ParsedField("ФИО", "X")])


def test_openrouter_mapper_rejects_missing_body_xml():
    template = _docx_with(["Hello"])
    client = _client({"oops": "no body_xml", "filled": 0, "missing": []})
    with pytest.raises(LLMError, match="body_xml"):
        OpenRouterTemplateMapper(client).fill(template, [ParsedField("ФИО", "X")])


def test_openrouter_mapper_rejects_unparseable_xml_after_substitution():
    template = _docx_with(["Hello"])
    # body_xml формально начинается/кончается правильно, но внутри сломанный XML
    bad_body = "<w:body><w:p><<<broken</w:body>"
    client = _client({"body_xml": bad_body, "filled": 0, "missing": []})
    with pytest.raises(LLMError, match="invalid docx"):
        OpenRouterTemplateMapper(client).fill(template, [ParsedField("ФИО", "X")])


def test_openrouter_mapper_filters_garbage_missing_entries():
    template = _docx_with(["Hello"])
    body = extract_body_xml(read_document_xml(template))
    client = _client({
        "body_xml": body,
        "filled": 0,
        "missing": ["valid", "", 42, None, "  trim  "],
    })
    result = OpenRouterTemplateMapper(client).fill(template, [ParsedField("X", "Y")])
    assert result.missing == ["valid", "trim"]
