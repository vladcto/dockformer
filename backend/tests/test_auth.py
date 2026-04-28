def test_register_returns_token_and_user(client):
    resp = client.post(
        "/auth/register",
        json={"email": "a@b.com", "password": "pass1234"},
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["token"]
    assert body["user"]["email"] == "a@b.com"


def test_register_duplicate_email(client):
    client.post("/auth/register", json={"email": "x@y.com", "password": "pass1234"})
    resp = client.post("/auth/register", json={"email": "x@y.com", "password": "pass1234"})
    assert resp.status_code == 409


def test_login_success(client):
    client.post("/auth/register", json={"email": "l@l.com", "password": "pass1234"})
    resp = client.post("/auth/login", json={"email": "l@l.com", "password": "pass1234"})
    assert resp.status_code == 200
    assert resp.json()["token"]


def test_login_wrong_password(client):
    client.post("/auth/register", json={"email": "l@l.com", "password": "pass1234"})
    resp = client.post("/auth/login", json={"email": "l@l.com", "password": "WRONG"})
    assert resp.status_code == 401


def test_login_unknown_email(client):
    resp = client.post("/auth/login", json={"email": "nope@x.com", "password": "pass1234"})
    assert resp.status_code == 401


def test_forgot_password_returns_204(client):
    resp = client.post("/auth/forgot-password", json={"email": "any@x.com"})
    assert resp.status_code == 204


def test_me_requires_auth(client):
    resp = client.get("/me")
    assert resp.status_code == 401


def test_me_with_valid_token(client, auth_headers):
    resp = client.get("/me", headers=auth_headers)
    assert resp.status_code == 200
    assert resp.json() == {"email": "user@example.com", "storage": "device"}


def test_me_with_invalid_token(client):
    resp = client.get("/me", headers={"Authorization": "Bearer garbage"})
    assert resp.status_code == 401
