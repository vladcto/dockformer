"""Smart template filler. Принимает байты DOCX и пул полей, возвращает заполненный DOCX.

OpenRouter-вариант посылает в LLM содержимое `<w:body>` (фрагмент `word/document.xml`),
получает обратно изменённый `<w:body>` и сплайсит его в zip-архив. Это «честный»
путь — сохраняет namespaces, форматирование, embedded-ресурсы. Платим бóльшим
числом токенов и валидируем результат python-docx-ом.

Mock работает через простую `{{key}}`-подстановку (см. `docx_filler.apply_simple_substitutions`).
"""
from __future__ import annotations

import logging
from dataclasses import dataclass, field
from typing import Protocol

from .. import config as _config
from .docx_filler import (
    apply_simple_substitutions,
    extract_body_xml,
    read_document_xml,
    replace_document_xml,
    splice_body_xml,
    validate_docx,
)
from .llm import LLMError, OpenRouterClient
from .parser import ParsedField

logger = logging.getLogger(__name__)


@dataclass
class TemplateFillResult:
    file_bytes: bytes
    filled: int = 0
    missing: list[str] = field(default_factory=list)


class TemplateMapper(Protocol):
    def fill(self, template_bytes: bytes, pool: list[ParsedField]) -> TemplateFillResult: ...


class MockTemplateMapper:
    """Подставляет `{{key}}` по точному совпадению ключа. Без сети."""

    def fill(self, template_bytes: bytes, pool: list[ParsedField]) -> TemplateFillResult:
        by_key: dict[str, str] = {}
        for f in pool:
            by_key[f.key] = f.value  # пересечения — последний выигрывает
        new_bytes, filled, missing = apply_simple_substitutions(template_bytes, by_key)
        return TemplateFillResult(file_bytes=new_bytes, filled=filled, missing=missing)


_SYSTEM_PROMPT = (
    "Ты заполняешь DOCX-шаблон. Тебе дан фрагмент тела документа в формате OOXML "
    "(`<w:body>...</w:body>` из `word/document.xml`) и пул извлечённых полей.\n"
    "\n"
    "В шаблоне могут быть ЯВНЫЕ плейсхолдеры (`{{name}}`, `<<name>>`) или НЕЯВНЫЕ пропуски: "
    "подчёркивания (`___`, `______`), слова-маркеры («вставить», «указать», «(дата)», «(подпись)»), "
    "пробелы после двоеточия / тире / в табличных ячейках, или просто пустота там, где по смыслу "
    "должно быть конкретное значение.\n"
    "\n"
    "Твоя задача — вернуть тот же `<w:body>` с подставленными значениями. ВАЖНО:\n"
    "1. Изменять можно только текст внутри `<w:t>...</w:t>`. При необходимости можно "
    "удалять/добавлять `<w:t>`-узлы внутри существующих `<w:r>`.\n"
    "2. НЕ меняй атрибуты тегов, не трогай `<w:rPr>`, `<w:pPr>`, `<w:tblPr>`, `<w:sectPr>`.\n"
    "3. НЕ удаляй и не добавляй `<w:p>`, `<w:tbl>`, `<w:tr>`, `<w:tc>` — структура должна остаться.\n"
    "4. Сохрани все namespace-префиксы как в исходнике (`w:`, `r:`, и т.д.).\n"
    "5. Используй ТОЛЬКО значения из пула. Не выдумывай и не нормализуй.\n"
    "6. Если для пропуска нет очевидного значения — оставь пропуск как есть и опиши его в `missing`.\n"
    "7. Если значение из пула явно не подходит по смыслу — не подставляй приблизительно.\n"
    "8. Не оборачивай ответ в Markdown-блок ```.\n"
    "\n"
    "Верни строго JSON-объект:\n"
    "{\n"
    '  "body_xml": "<w:body ...>...</w:body>",\n'
    '  "filled": <int — общее число вставленных значений>,\n'
    '  "missing": ["<краткое описание непокрытого пропуска>", ...]\n'
    "}"
)


def _format_user_prompt(body_xml: str, pool: list[ParsedField]) -> str:
    pool_lines = "\n".join(f"- {f.key}: {f.value}" for f in pool)
    return (
        "=== body_xml (current contents of <w:body>) ===\n"
        f"{body_xml}\n"
        "\n"
        "=== Pool ===\n"
        f"{pool_lines}"
    )


class OpenRouterTemplateMapper:
    def __init__(self, client: OpenRouterClient) -> None:
        self._client = client

    def fill(self, template_bytes: bytes, pool: list[ParsedField]) -> TemplateFillResult:
        if not pool:
            return TemplateFillResult(file_bytes=template_bytes)

        document_xml = read_document_xml(template_bytes)
        body_xml = extract_body_xml(document_xml)

        user_prompt = _format_user_prompt(body_xml, pool)
        payload = self._client.complete_json(
            system=_SYSTEM_PROMPT,
            user=user_prompt,
            max_tokens=_config.settings.llm_mapper_max_tokens,
        )

        new_body = payload.get("body_xml")
        if not isinstance(new_body, str):
            raise LLMError(f"template mapper: 'body_xml' must be string, got {type(new_body).__name__}")
        new_body = new_body.strip()
        if not new_body.startswith("<w:body") or not new_body.endswith("</w:body>"):
            raise LLMError("template mapper: returned body_xml is malformed (missing <w:body>...</w:body>)")

        new_document_xml = splice_body_xml(document_xml, new_body)
        new_bytes = replace_document_xml(template_bytes, new_document_xml)

        try:
            validate_docx(new_bytes)
        except ValueError as e:
            raise LLMError(f"template mapper: invalid docx after substitution: {e}") from e

        filled = payload.get("filled")
        if not isinstance(filled, int) or filled < 0:
            filled = 0

        missing_raw = payload.get("missing")
        missing: list[str] = []
        if isinstance(missing_raw, list):
            for m in missing_raw:
                if isinstance(m, str) and m.strip():
                    missing.append(m.strip())

        return TemplateFillResult(file_bytes=new_bytes, filled=filled, missing=missing)


def get_template_mapper() -> TemplateMapper:
    backend = _config.settings.llm_backend.lower()
    if backend == "openrouter":
        s = _config.settings
        return OpenRouterTemplateMapper(
            OpenRouterClient(
                api_key=s.openrouter_api_key,
                base_url=s.openrouter_base_url,
                model=s.openrouter_model,
                timeout=s.llm_timeout_s,
            )
        )
    return MockTemplateMapper()
