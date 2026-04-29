"""OCR-сервис.

Сейчас два бэкенда: `tesseract` (продакшен) и `mock` (тесты/демо без зависимостей).
Выбор — через `settings.ocr_backend`. Позже сюда подключим HuggingFace-модель.
"""
from __future__ import annotations

import os
from typing import Protocol

from .. import config as _config


class OCR(Protocol):
    def run(self, file_path: str) -> str: ...


class MockOCR:
    """Детерминированный stub без внешних зависимостей."""

    def run(self, file_path: str) -> str:
        return (
            "ФИО: Иванов Иван Иванович\n"
            "Дата рождения: 01.01.1990\n"
            "Серия и номер: 1234 567890\n"
            "Адрес: г. Москва, ул. Ленина, д. 1\n"
            "Телефон: +7 999 123-45-67\n"
            "Email: ivanov@example.com\n"
        )


class TesseractOCR:
    """Реальный OCR: pytesseract + предобработка изображений.

    Усиления точности:
    - LSTM-движок (`--oem 1`) и подходящий PSM (по умолчанию 6 — единый блок текста);
    - апскейл мелких сканов до `min_side_px` по короткой стороне (LANCZOS) — у tesseract заметно проседает качество на тексте < ~1.5k px;
    - перевод в L (grayscale) + `autocontrast` для выравнивания экспозиции;
    - PDF рендерим на 300 DPI вместо 72.
    Тексты PDF-страниц склеиваются `\\n\\n`.
    """

    def __init__(
        self,
        languages: str = "rus+eng",
        pdf_dpi: int = 300,
        psm: int = 6,
        oem: int = 1,
        min_side_px: int = 1600,
    ) -> None:
        self.languages = languages
        self.pdf_dpi = pdf_dpi
        self.psm = psm
        self.oem = oem
        self.min_side_px = min_side_px

    @property
    def _tess_config(self) -> str:
        return f"--oem {self.oem} --psm {self.psm}"

    def _preprocess(self, img):
        from PIL import Image, ImageOps

        if img.mode != "L":
            img = ImageOps.exif_transpose(img).convert("L")
        short_side = min(img.size)
        if short_side and short_side < self.min_side_px:
            scale = self.min_side_px / short_side
            new_size = (int(img.width * scale), int(img.height * scale))
            img = img.resize(new_size, Image.LANCZOS)
        return ImageOps.autocontrast(img, cutoff=1)

    def run(self, file_path: str) -> str:
        import pytesseract  # ленивый импорт — тесты могут работать без установленного tesseract
        from PIL import Image

        ext = os.path.splitext(file_path)[1].lower()
        if ext == ".pdf":
            return self._run_pdf(file_path, pytesseract)
        with Image.open(file_path) as img:
            return pytesseract.image_to_string(
                self._preprocess(img), lang=self.languages, config=self._tess_config
            )

    def _run_pdf(self, file_path: str, pytesseract) -> str:
        import pypdfium2 as pdfium

        pdf = pdfium.PdfDocument(file_path)
        try:
            scale = self.pdf_dpi / 72.0
            pages_text: list[str] = []
            for page in pdf:
                bitmap = page.render(scale=scale)
                pil_image = bitmap.to_pil()
                try:
                    pages_text.append(
                        pytesseract.image_to_string(
                            self._preprocess(pil_image),
                            lang=self.languages,
                            config=self._tess_config,
                        )
                    )
                finally:
                    pil_image.close()
                page.close()
            return "\n\n".join(pages_text)
        finally:
            pdf.close()


def get_ocr() -> OCR:
    backend = _config.settings.ocr_backend.lower()
    if backend == "mock":
        return MockOCR()
    s = _config.settings
    return TesseractOCR(
        languages=s.ocr_languages,
        pdf_dpi=s.ocr_pdf_dpi,
        psm=s.ocr_psm,
        oem=s.ocr_oem,
        min_side_px=s.ocr_min_side_px,
    )

