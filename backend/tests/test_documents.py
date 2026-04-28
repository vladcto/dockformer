import time


def _upload(client, headers, name="scan.png", content=b"\x89PNG\r\n\x1a\n_fake_", ctype="image/png"):
    return client.post(
        "/documents",
        headers=headers,
        files={"file": (name, content, ctype)},
    )


def _wait_for_status(client, headers, doc_id: int, target: str = "success", timeout: float = 5.0) -> dict:
    deadline = time.time() + timeout
    while time.time() < deadline:
        resp = client.get(f"/documents/{doc_id}", headers=headers)
        assert resp.status_code == 200
        body = resp.json()
        if body["status"] == target:
            return body
        time.sleep(0.1)
    raise AssertionError(f"document did not reach status={target}, last={body}")


def test_upload_requires_auth(client):
    resp = _upload(client, headers={})
    assert resp.status_code == 401


def test_upload_rejects_unsupported_mime(client, auth_headers):
    resp = client.post(
        "/documents",
        headers=auth_headers,
        files={"file": ("notes.txt", b"hello", "text/plain")},
    )
    assert resp.status_code == 415


def test_upload_starts_processing_then_success(client, auth_headers):
    resp = _upload(client, auth_headers)
    assert resp.status_code == 200, resp.text
    body = resp.json()
    assert body["status"] == "processing"
    doc_id = body["id"]

    final = _wait_for_status(client, auth_headers, doc_id, "success")
    assert len(final["fields"]) > 0
    assert any(f["key"] == "ФИО" for f in final["fields"])
    assert final["name"] == "scan.png"


def test_list_documents_returns_only_own(client, auth_headers):
    _upload(client, auth_headers, name="a.png").raise_for_status()
    _upload(client, auth_headers, name="b.png").raise_for_status()

    other = client.post("/auth/register", json={"email": "other@x.com", "password": "pass1234"}).json()
    other_headers = {"Authorization": f"Bearer {other['token']}"}
    _upload(client, other_headers, name="other.png").raise_for_status()

    resp = client.get("/documents", headers=auth_headers)
    assert resp.status_code == 200
    docs = resp.json()
    assert {d["name"] for d in docs} == {"a.png", "b.png"}


def test_get_document_404_when_not_owned(client, auth_headers):
    resp = _upload(client, auth_headers)
    doc_id = resp.json()["id"]

    other = client.post("/auth/register", json={"email": "other@x.com", "password": "pass1234"}).json()
    other_headers = {"Authorization": f"Bearer {other['token']}"}
    resp = client.get(f"/documents/{doc_id}", headers=other_headers)
    assert resp.status_code == 404


def test_update_document_renames_and_replaces_fields(client, auth_headers):
    doc_id = _upload(client, auth_headers).json()["id"]
    _wait_for_status(client, auth_headers, doc_id, "success")

    payload = {
        "name": "Паспорт.pdf",
        "fields": [
            {"key": "ФИО", "value": "Петров Пётр"},
            {"key": "ИНН", "value": "1234567890"},
        ],
    }
    resp = client.put(f"/documents/{doc_id}", headers=auth_headers, json=payload)
    assert resp.status_code == 200
    body = resp.json()
    assert body["name"] == "Паспорт.pdf"
    assert [f["key"] for f in body["fields"]] == ["ФИО", "ИНН"]
    assert body["fields"][0]["value"] == "Петров Пётр"


def test_update_only_name_keeps_fields(client, auth_headers):
    doc_id = _upload(client, auth_headers).json()["id"]
    _wait_for_status(client, auth_headers, doc_id, "success")
    before = client.get(f"/documents/{doc_id}", headers=auth_headers).json()["fields"]

    resp = client.put(f"/documents/{doc_id}", headers=auth_headers, json={"name": "renamed.png"})
    assert resp.status_code == 200
    after = resp.json()
    assert after["name"] == "renamed.png"
    assert after["fields"] == before


def test_delete_document(client, auth_headers):
    doc_id = _upload(client, auth_headers).json()["id"]

    resp = client.delete(f"/documents/{doc_id}", headers=auth_headers)
    assert resp.status_code == 204

    resp = client.get(f"/documents/{doc_id}", headers=auth_headers)
    assert resp.status_code == 404


def test_meta_string_format(client, auth_headers):
    doc_id = _upload(client, auth_headers).json()["id"]
    _wait_for_status(client, auth_headers, doc_id, "success")
    body = client.get(f"/documents/{doc_id}", headers=auth_headers).json()
    assert " полей · " in body["meta"]
