import io

from docx import Document as DocxDocument

from app.services.docx_filler import (
    apply_simple_substitutions,
    extract_body_xml,
    read_document_xml,
    replace_document_xml,
    splice_body_xml,
    validate_docx,
)
from app.services.ocr import MockOCR
from app.services.parser import MockLLMParser


def _docx_with(paragraphs: list[str]) -> bytes:
    doc = DocxDocument()
    for p in paragraphs:
        doc.add_paragraph(p)
    buf = io.BytesIO()
    doc.save(buf)
    return buf.getvalue()


def test_mock_ocr_returns_predictable_lines():
    text = MockOCR().run("ignored")
    assert "ФИО:" in text
    assert "Email:" in text


def test_mock_parser_returns_fixed_list_aligned_with_mock_ocr():
    fields = MockLLMParser().parse("anything goes here")
    keys = [f.key for f in fields]
    assert keys == ["ФИО", "Дата рождения", "Серия и номер", "Адрес", "Телефон", "Email"]
    assert fields[0].value == "Иванов Иван Иванович"


# ---------- apply_simple_substitutions (используется MockTemplateMapper) ----------


def test_simple_substitutions_counts_filled_and_missing():
    template = _docx_with(["A: {{ФИО}}", "B: {{Адрес}}", "C: {{Unknown}}"])
    out_bytes, filled, missing = apply_simple_substitutions(
        template, {"ФИО": "Иванов", "Адрес": "Москва"}
    )

    assert filled == 2
    assert missing == ["Unknown"]

    out = DocxDocument(io.BytesIO(out_bytes))
    text = "\n".join(p.text for p in out.paragraphs)
    assert "Иванов" in text and "Москва" in text
    assert "{{Unknown}}" in text  # ненайденный плейсхолдер сохранился as-is


def test_simple_substitutions_handles_table_cells():
    doc = DocxDocument()
    table = doc.add_table(rows=1, cols=2)
    table.rows[0].cells[0].paragraphs[0].add_run("Имя: {{ФИО}}")
    table.rows[0].cells[1].paragraphs[0].add_run("{{Возраст}}")
    buf = io.BytesIO()
    doc.save(buf)

    out_bytes, filled, missing = apply_simple_substitutions(
        buf.getvalue(), {"ФИО": "Иванов", "Возраст": "30"}
    )
    assert filled == 2
    assert missing == []

    out = DocxDocument(io.BytesIO(out_bytes))
    cell_texts = [c.text for row in out.tables[0].rows for c in row.cells]
    assert any("Иванов" in t for t in cell_texts)
    assert any("30" in t for t in cell_texts)


def test_simple_substitutions_no_placeholders():
    template = _docx_with(["No placeholders here"])
    out_bytes, filled, missing = apply_simple_substitutions(template, {"ФИО": "X"})
    assert filled == 0
    assert missing == []
    out = DocxDocument(io.BytesIO(out_bytes))
    assert out.paragraphs[0].text == "No placeholders here"


# ---------- ZIP / XML helpers (используются OpenRouterTemplateMapper) ----------


def test_read_document_xml_returns_body():
    template = _docx_with(["Hello"])
    xml = read_document_xml(template)
    assert "<w:body" in xml and "</w:body>" in xml
    assert "<w:document" in xml


def test_extract_and_splice_body_round_trip():
    template = _docx_with(["Hello"])
    xml = read_document_xml(template)
    body = extract_body_xml(xml)
    assert body.startswith("<w:body") and body.endswith("</w:body>")

    new_body = body.replace("Hello", "World")
    new_xml = splice_body_xml(xml, new_body)
    assert "World" in new_xml
    assert "Hello" not in new_xml
    # Outside-body content (e.g. <w:document>, sectPr namespaces) untouched
    assert "<w:document" in new_xml


def test_replace_document_xml_keeps_other_zip_members_intact():
    template = _docx_with(["Hello"])
    xml = read_document_xml(template)
    new_xml = xml.replace("Hello", "Goodbye")
    new_bytes = replace_document_xml(template, new_xml)

    out = DocxDocument(io.BytesIO(new_bytes))
    assert out.paragraphs[0].text == "Goodbye"


def test_validate_docx_passes_for_valid_bytes():
    validate_docx(_docx_with(["x"]))  # no raise


def test_validate_docx_raises_on_garbage():
    import pytest
    with pytest.raises(ValueError):
        validate_docx(b"not a docx")
