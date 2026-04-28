import io
import time
from urllib.parse import unquote

from docx import Document as DocxDocument


def _make_template(text: str) -> bytes:
    doc = DocxDocument()
    doc.add_paragraph(text)
    buf = io.BytesIO()
    doc.save(buf)
    return buf.getvalue()


def _wait_for_success(client, headers, doc_id, timeout=5.0):
    deadline = time.time() + timeout
    while time.time() < deadline:
        body = client.get(f"/documents/{doc_id}", headers=headers).json()
        if body["status"] == "success":
            return body
        time.sleep(0.1)
    raise AssertionError("document never reached success")


def _upload_doc(client, headers):
    resp = client.post(
        "/documents",
        headers=headers,
        files={"file": ("scan.png", b"\x89PNG\r\n\x1a\n_fake_", "image/png")},
    )
    assert resp.status_code == 200
    doc_id = resp.json()["id"]
    _wait_for_success(client, headers, doc_id)
    return doc_id


def test_fill_substitutes_known_placeholders(client, auth_headers):
    doc_id = _upload_doc(client, auth_headers)
    template = _make_template("Имя: {{ФИО}}; Адрес: {{Адрес}}; Кошка: {{Питомец}}")

    resp = client.post(
        "/forms/fill",
        headers=auth_headers,
        files={"template": ("contract.docx", template,
                            "application/vnd.openxmlformats-officedocument.wordprocessingml.document")},
        data={"documentIds": [str(doc_id)]},
    )
    assert resp.status_code == 200, resp.text
    assert resp.headers["x-filled-count"] == "2"
    assert unquote(resp.headers["x-missing"]) == "Питомец"
    disposition = resp.headers["content-disposition"]
    assert "contract_filled_" in unquote(disposition)
    assert ".docx" in disposition

    out = DocxDocument(io.BytesIO(resp.content))
    text = "\n".join(p.text for p in out.paragraphs)
    assert "Иванов Иван Иванович" in text
    assert "{{Питомец}}" in text  # отсутствующий плейсхолдер сохранён as-is
    assert "{{ФИО}}" not in text


def test_fill_rejects_non_docx(client, auth_headers):
    doc_id = _upload_doc(client, auth_headers)
    resp = client.post(
        "/forms/fill",
        headers=auth_headers,
        files={"template": ("plain.txt", b"hello", "text/plain")},
        data={"documentIds": [str(doc_id)]},
    )
    assert resp.status_code == 415


def test_fill_404_for_foreign_documents(client, auth_headers):
    other = client.post("/auth/register", json={"email": "x@x.com", "password": "pass1234"}).json()
    other_headers = {"Authorization": f"Bearer {other['token']}"}
    other_doc = _upload_doc(client, other_headers)

    template = _make_template("{{ФИО}}")
    resp = client.post(
        "/forms/fill",
        headers=auth_headers,
        files={"template": ("t.docx", template,
                            "application/vnd.openxmlformats-officedocument.wordprocessingml.document")},
        data={"documentIds": [str(other_doc)]},
    )
    assert resp.status_code == 404


def test_fill_requires_auth(client):
    template = _make_template("{{ФИО}}")
    resp = client.post(
        "/forms/fill",
        files={"template": ("t.docx", template,
                            "application/vnd.openxmlformats-officedocument.wordprocessingml.document")},
        data={"documentIds": ["1"]},
    )
    assert resp.status_code == 401
