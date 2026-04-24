"""Низкоуровневые операции с DOCX (zip + OOXML XML).

Шаблон DOCX — это zip-архив с `word/document.xml` внутри. Тело документа —
тег `<w:body>...</w:body>`. LLM-проход меняет именно `<w:body>`, мы
сплайсим его обратно в `document.xml` и пересобираем zip — namespaces,
заголовки, embedded-ресурсы шаблона остаются нетронутыми.

Mock-вариант (без LLM) делает простую `{{key}}`-подстановку через python-docx —
для тестов и smoke-режима без сети.
"""
from __future__ import annotations

import io
import re
import zipfile

from docx import Document as DocxDocument

DOCUMENT_XML_PATH = "word/document.xml"
_PLACEHOLDER_RE = re.compile(r"\{\{\s*([^{}]+?)\s*\}\}")
_BODY_RE = re.compile(r"<w:body\b[^>]*>.*?</w:body>", re.DOTALL)


# ---------- ZIP / XML helpers (используются OpenRouter-маппером) ----------


def read_document_xml(template_bytes: bytes) -> str:
    with zipfile.ZipFile(io.BytesIO(template_bytes)) as zf:
        return zf.read(DOCUMENT_XML_PATH).decode("utf-8")


def replace_document_xml(template_bytes: bytes, new_xml: str) -> bytes:
    """Возвращает новый docx с заменённым `word/document.xml`. Прочие файлы шаблона
    (стили, изображения, нумерация) переносятся как есть."""
    src = io.BytesIO(template_bytes)
    dst = io.BytesIO()
    new_bytes = new_xml.encode("utf-8")
    with zipfile.ZipFile(src, "r") as zin, zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = new_bytes if item.filename == DOCUMENT_XML_PATH else zin.read(item.filename)
            zout.writestr(item, data)
    return dst.getvalue()


def extract_body_xml(document_xml: str) -> str:
    """Возвращает строку `<w:body ...>...</w:body>` из `document.xml`."""
    m = _BODY_RE.search(document_xml)
    if not m:
        raise ValueError("document.xml does not contain <w:body>")
    return m.group(0)


def splice_body_xml(document_xml: str, new_body_xml: str) -> str:
    """Заменяет `<w:body>...</w:body>` в `document.xml` на `new_body_xml`."""
    m = _BODY_RE.search(document_xml)
    if not m:
        raise ValueError("document.xml does not contain <w:body>")
    return document_xml[: m.start()] + new_body_xml + document_xml[m.end():]


def validate_docx(template_bytes: bytes) -> None:
    """Пытается открыть docx через python-docx. Любая ошибка → ValueError."""
    try:
        DocxDocument(io.BytesIO(template_bytes))
    except Exception as e:
        raise ValueError(f"resulting docx is not parseable: {e}") from e


# ---------- Mock-режим: простая {{key}}-подстановка через python-docx ----------


def _iter_paragraphs(doc):
    yield from doc.paragraphs
    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                yield from cell.paragraphs


def _replace_in_paragraph(paragraph, by_key: dict[str, str]) -> tuple[int, list[str]]:
    """Возвращает (число вставок в этом абзаце, список ненайденных ключей)."""
    text = "".join(run.text for run in paragraph.runs)
    if not _PLACEHOLDER_RE.search(text):
        return 0, []

    filled = 0
    missing: list[str] = []
    new_text = text
    for m in _PLACEHOLDER_RE.finditer(text):
        key = m.group(1).strip()
        if key in by_key:
            new_text = new_text.replace(m.group(0), by_key[key])
            filled += 1
        else:
            missing.append(key)

    if filled and paragraph.runs:
        paragraph.runs[0].text = new_text
        for run in paragraph.runs[1:]:
            run.text = ""
    elif filled:
        paragraph.add_run(new_text)
    return filled, missing


def apply_simple_substitutions(template_bytes: bytes, by_key: dict[str, str]) -> tuple[bytes, int, list[str]]:
    """Подставляет `{{key}}` по точному совпадению ключа. Возвращает (bytes, filled, missing)."""
    doc = DocxDocument(io.BytesIO(template_bytes))
    filled_total = 0
    missing: list[str] = []
    for paragraph in _iter_paragraphs(doc):
        cnt, miss = _replace_in_paragraph(paragraph, by_key)
        filled_total += cnt
        for k in miss:
            if k not in missing:
                missing.append(k)
    out = io.BytesIO()
    doc.save(out)
    return out.getvalue(), filled_total, missing
