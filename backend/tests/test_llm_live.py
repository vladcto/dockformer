"""Live-тесты OpenRouter. Запускаются только при LLM_LIVE_TESTS=1."""
from __future__ import annotations

import io
import os

import pytest
from docx import Document as DocxDocument

from app.config import settings
from app.services.llm import OpenRouterClient
from app.services.parser import OpenRouterParser, ParsedField
from app.services.template_mapper import OpenRouterTemplateMapper

pytestmark = pytest.mark.skipif(
    os.getenv("LLM_LIVE_TESTS") != "1",
    reason="set LLM_LIVE_TESTS=1 to run live OpenRouter tests",
)


def _client() -> OpenRouterClient:
    return OpenRouterClient(
        api_key=settings.openrouter_api_key,
        base_url=settings.openrouter_base_url,
        model=settings.openrouter_model,
        timeout=settings.llm_timeout_s,
    )


def _docx_with(paragraphs: list[str]) -> bytes:
    doc = DocxDocument()
    for p in paragraphs:
        doc.add_paragraph(p)
    buf = io.BytesIO()
    doc.save(buf)
    return buf.getvalue()


def test_live_parser_extracts_fio():
    text = (
        "Паспорт гражданина РФ\n"
        "Иванов Иван Иванович\n"
        "Дата рождения: 01.01.1990\n"
        "Серия и номер 1234 567890\n"
    )
    fields = OpenRouterParser(_client()).parse(text)
    keys = [f.key.lower() for f in fields]
    assert any("фио" in k or "имя" in k for k in keys)


def test_live_template_mapper_fills_underscores():
    template = _docx_with([
        "Договор аренды от 05.05.2026",
        "Арендатор: ___________________________",
        "Адрес: _______________________________",
    ])
    pool = [
        ParsedField("ФИО", "Иванов Иван Иванович"),
        ParsedField("Адрес", "г. Москва, ул. Ленина, д. 1"),
    ]
    result = OpenRouterTemplateMapper(_client()).fill(template, pool)
    out = DocxDocument(io.BytesIO(result.file_bytes))
    full = "\n".join(p.text for p in out.paragraphs)
    assert "Иванов" in full
    assert "Москва" in full
