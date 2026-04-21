import os
import shutil
from fastapi import UploadFile

from .config import settings


def save_upload(user_id: int, document_id: int, upload: UploadFile) -> tuple[str, int]:
    safe_name = os.path.basename(upload.filename or "file")
    target_dir = os.path.join(settings.upload_dir, str(user_id), str(document_id))
    os.makedirs(target_dir, exist_ok=True)
    path = os.path.join(target_dir, safe_name)
    with open(path, "wb") as f:
        shutil.copyfileobj(upload.file, f)
    size = os.path.getsize(path)
    return path, size


def delete_document_dir(user_id: int, document_id: int) -> None:
    target_dir = os.path.join(settings.upload_dir, str(user_id), str(document_id))
    if os.path.isdir(target_dir):
        shutil.rmtree(target_dir, ignore_errors=True)
