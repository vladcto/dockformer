from datetime import datetime
from pydantic import BaseModel, EmailStr, Field as PydField


class RegisterIn(BaseModel):
    email: EmailStr
    password: str = PydField(min_length=4)


class LoginIn(BaseModel):
    email: EmailStr
    password: str


class ForgotPasswordIn(BaseModel):
    email: EmailStr


class UserOut(BaseModel):
    id: int
    email: EmailStr

    class Config:
        from_attributes = True


class AuthOut(BaseModel):
    token: str
    user: UserOut


class MeOut(BaseModel):
    email: EmailStr
    storage: str = "device"


class FieldIn(BaseModel):
    key: str
    value: str


class FieldOut(BaseModel):
    key: str
    value: str

    class Config:
        from_attributes = True


def _format_meta(field_count: int, created_at: datetime) -> str:
    return f"{field_count} полей · {created_at.strftime('%d.%m.%Y, %H:%M')}"


class DocumentShort(BaseModel):
    """Используется ответом POST /documents (только id и status)."""
    id: int
    status: str


class DocumentOut(BaseModel):
    id: int
    name: str
    meta: str
    status: str
    fields: list[FieldOut]
    createdAt: datetime
    hasFile: bool

    @classmethod
    def from_model(cls, doc) -> "DocumentOut":
        return cls(
            id=doc.id,
            name=doc.name,
            status=doc.status,
            fields=[FieldOut(key=f.key, value=f.value) for f in doc.fields],
            meta=_format_meta(len(doc.fields), doc.created_at),
            createdAt=doc.created_at,
            hasFile=bool(doc.file_path),
        )


class DocumentUpdateIn(BaseModel):
    name: str | None = None
    fields: list[FieldIn] | None = None
