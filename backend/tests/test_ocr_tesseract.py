"""Live-тесты TesseractOCR. Скипаются, если tesseract не установлен в системе."""
from __future__ import annotations

import os
import shutil

import pytest

if shutil.which("tesseract") is None:
    pytest.skip("tesseract binary not installed", allow_module_level=True)

from PIL import Image, ImageDraw, ImageFont

from app.services.ocr import TesseractOCR


def _make_image(path: str, lines: list[str]) -> None:
    img = Image.new("RGB", (1100, 60 * len(lines) + 40), "white")
    draw = ImageDraw.Draw(img)
    font = None
    for candidate in (
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/Library/Fonts/Arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ):
        if os.path.exists(candidate):
            font = ImageFont.truetype(candidate, 36)
            break
    y = 20
    for line in lines:
        draw.text((20, y), line, fill="black", font=font)
        y += 60
    img.save(path)


def test_tesseract_reads_english_image(tmp_path):
    p = tmp_path / "hello.png"
    _make_image(str(p), ["Hello World", "OCR works"])

    text = TesseractOCR(languages="eng").run(str(p))
    assert "Hello" in text
    assert "World" in text


def test_tesseract_reads_russian_image(tmp_path):
    p = tmp_path / "rus.png"
    _make_image(str(p), ["Иванов Иван", "Москва"])

    text = TesseractOCR(languages="rus+eng").run(str(p))
    assert "Иванов" in text
    assert "Москва" in text


def test_tesseract_reads_pdf(tmp_path):
    img_path = tmp_path / "page.png"
    _make_image(str(img_path), ["PDF Page One"])

    pdf_path = tmp_path / "doc.pdf"
    Image.open(img_path).convert("RGB").save(pdf_path, "PDF")

    text = TesseractOCR(languages="eng").run(str(pdf_path))
    assert "PDF" in text
    assert "Page" in text
