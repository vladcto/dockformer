import logging
import os
from datetime import datetime
from urllib.parse import quote

from fastapi import APIRouter, Depends, File, Form, HTTPException, Response, UploadFile, status
from sqlalchemy.orm import Session

from ..db import get_db
from ..deps import get_current_user
from ..models import Document, User
from ..services.llm import LLMError
from ..services.parser import ParsedField
from ..services.template_mapper import get_template_mapper

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/forms", tags=["forms"])

DOCX_MIME = "application/vnd.openxmlformats-officedocument.wordprocessingml.document"


@router.post("/fill")
async def fill_form(
    template: UploadFile = File(...),
    documentIds: list[int] = Form(...),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Response:
    if not template.filename or not template.filename.lower().endswith(".docx"):
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail="Template must be a .docx file",
        )

    docs = (
        db.query(Document)
        .filter(Document.id.in_(documentIds), Document.user_id == user.id)
        .all()
    )
    if len(docs) != len(set(documentIds)):
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="One or more documents not found")

    pool: list[ParsedField] = [
        ParsedField(f.key, f.value) for doc in docs for f in doc.fields
    ]

    template_bytes = await template.read()
    logger.info(
        "forms/fill: template '%s' (%d bytes), pool=%d fields",
        template.filename, len(template_bytes), len(pool),
    )

    try:
        result = get_template_mapper().fill(template_bytes, pool)
    except LLMError as e:
        logger.exception("forms/fill: template mapper failed: %s", e)
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"LLM template mapping failed: {e}",
        )
    except ValueError as e:
        logger.exception("forms/fill: template parse failed: %s", e)
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Template is not a valid .docx: {e}",
        )

    base, _ = os.path.splitext(template.filename)
    out_name = f"{base}_filled_{datetime.utcnow().strftime('%Y-%m-%d')}.docx"

    logger.info(
        "forms/fill: filled=%d, missing=%s, output=%d bytes → %s",
        result.filled, result.missing, len(result.file_bytes), out_name,
    )

    headers = {
        "Content-Disposition": f"attachment; filename*=UTF-8''{quote(out_name)}",
        "X-Filled-Count": str(result.filled),
        "X-Missing": quote(",".join(result.missing)),
    }
    return Response(content=result.file_bytes, media_type=DOCX_MIME, headers=headers)
