import logging
import os

from fastapi import APIRouter, BackgroundTasks, Depends, File, HTTPException, Response, UploadFile, status
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session

logger = logging.getLogger(__name__)

from .. import db as db_module
from ..config import settings
from ..db import get_db
from ..deps import get_current_user
from ..models import Document, Field, User
from ..schemas import DocumentOut, DocumentShort, DocumentUpdateIn
from ..services.ocr import get_ocr
from ..services.parser import get_parser
from ..storage import delete_document_dir, save_upload

router = APIRouter(prefix="/documents", tags=["documents"])

ALLOWED_MIME = {"image/jpeg", "image/jpg", "image/png", "application/pdf"}


def _process_document(document_id: int) -> None:
    """Фоновая обработка: OCR → Parser → fields, обновляет статус."""
    db = db_module.SessionLocal()
    try:
        doc = db.query(Document).filter(Document.id == document_id).first()
        if doc is None:
            logger.warning("doc %s not found in bg task", document_id)
            return
        logger.info("doc %s: starting OCR (path=%s)", document_id, doc.file_path)
        try:
            text = get_ocr().run(doc.file_path or "")
            logger.info(
                "doc %s: OCR done, %d chars extracted\n--- begin OCR text ---\n%s\n--- end OCR text ---",
                document_id, len(text), text,
            )
            parsed = get_parser().parse(text)
            doc.fields = [
                Field(key=p.key, value=p.value, order=i) for i, p in enumerate(parsed)
            ]
            doc.status = "success"
            logger.info("doc %s: parsed %d fields → status=success", document_id, len(parsed))
        except Exception:
            logger.exception("doc %s: OCR/parse failed", document_id)
            doc.status = "error"
        db.commit()
    finally:
        db.close()


@router.post("", response_model=DocumentShort)
async def upload_document(
    background_tasks: BackgroundTasks,
    file: UploadFile = File(...),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> DocumentShort:
    if file.content_type not in ALLOWED_MIME:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=f"Unsupported file type: {file.content_type}",
        )

    doc = Document(user_id=user.id, name=file.filename or "document", status="processing")
    db.add(doc)
    db.commit()
    db.refresh(doc)

    path, size = save_upload(user.id, doc.id, file)

    max_bytes = settings.max_upload_mb * 1024 * 1024
    if size > max_bytes:
        os.remove(path)
        db.delete(doc)
        db.commit()
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail=f"File exceeds {settings.max_upload_mb} MB",
        )

    doc.file_path = path
    doc.file_size = size
    db.commit()

    background_tasks.add_task(_process_document, doc.id)
    return DocumentShort(id=doc.id, status=doc.status)


@router.get("", response_model=list[DocumentOut])
def list_documents(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[DocumentOut]:
    docs = (
        db.query(Document)
        .filter(Document.user_id == user.id)
        .order_by(Document.created_at.desc())
        .all()
    )
    return [DocumentOut.from_model(d) for d in docs]


def _get_owned_document(doc_id: int, user: User, db: Session) -> Document:
    doc = db.query(Document).filter(Document.id == doc_id, Document.user_id == user.id).first()
    if doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")
    return doc


@router.get("/{doc_id}/file")
def get_document_file(
    doc_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> FileResponse:
    doc = _get_owned_document(doc_id, user, db)
    if not doc.file_path or not os.path.isfile(doc.file_path):
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="File not found")
    return FileResponse(doc.file_path, filename=doc.name)


@router.get("/{doc_id}", response_model=DocumentOut)
def get_document(
    doc_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> DocumentOut:
    return DocumentOut.from_model(_get_owned_document(doc_id, user, db))


@router.put("/{doc_id}", response_model=DocumentOut)
def update_document(
    doc_id: int,
    payload: DocumentUpdateIn,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> DocumentOut:
    doc = _get_owned_document(doc_id, user, db)
    if payload.name is not None:
        doc.name = payload.name
    if payload.fields is not None:
        doc.fields = [
            Field(key=f.key, value=f.value, order=i) for i, f in enumerate(payload.fields)
        ]
    db.commit()
    db.refresh(doc)
    return DocumentOut.from_model(doc)


@router.delete("/{doc_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_document(
    doc_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Response:
    doc = _get_owned_document(doc_id, user, db)
    db.delete(doc)
    db.commit()
    delete_document_dir(user.id, doc_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
