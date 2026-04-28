"""Юнит-тесты OpenRouterClient. Сеть замокана через httpx.MockTransport."""
from __future__ import annotations

import json

import httpx
import pytest

from app.services.llm import LLMError, OpenRouterClient


def _ok_response(content: str | dict) -> dict:
    if isinstance(content, dict):
        content = json.dumps(content)
    return {"choices": [{"message": {"content": content}}]}


def _client_with(handler) -> OpenRouterClient:
    transport = httpx.MockTransport(handler)
    return OpenRouterClient(api_key="test-key", transport=transport)


def test_complete_json_success_round_trip():
    captured: dict = {}

    def handler(request: httpx.Request) -> httpx.Response:
        captured["url"] = str(request.url)
        captured["headers"] = dict(request.headers)
        captured["body"] = json.loads(request.content.decode())
        return httpx.Response(200, json=_ok_response({"fields": [{"key": "X", "value": "Y"}]}))

    client = _client_with(handler)
    out = client.complete_json(system="sys", user="usr")

    assert out == {"fields": [{"key": "X", "value": "Y"}]}
    assert captured["url"].endswith("/chat/completions")
    assert captured["headers"]["authorization"].startswith("Bearer ")
    body = captured["body"]
    assert body["model"].startswith("anthropic/claude-sonnet-")
    assert body["temperature"] == 0.0
    assert body["response_format"] == {"type": "json_object"}
    assert body["messages"][0] == {"role": "system", "content": "sys"}
    assert body["messages"][1] == {"role": "user", "content": "usr"}


def test_http_error_raises_llmerror():
    def handler(request: httpx.Request) -> httpx.Response:
        return httpx.Response(500, text="boom")

    client = _client_with(handler)
    with pytest.raises(LLMError, match="HTTP 500"):
        client.complete_json("s", "u")


def test_invalid_json_in_message_raises():
    def handler(request: httpx.Request) -> httpx.Response:
        return httpx.Response(200, json=_ok_response("not a json"))

    client = _client_with(handler)
    with pytest.raises(LLMError, match="non-JSON"):
        client.complete_json("s", "u")


def test_non_object_json_raises():
    def handler(request: httpx.Request) -> httpx.Response:
        return httpx.Response(200, json=_ok_response("[1,2,3]"))

    client = _client_with(handler)
    with pytest.raises(LLMError, match="non-object"):
        client.complete_json("s", "u")


def test_unexpected_response_shape_raises():
    def handler(request: httpx.Request) -> httpx.Response:
        return httpx.Response(200, json={"weird": "shape"})

    client = _client_with(handler)
    with pytest.raises(LLMError, match="unexpected response shape"):
        client.complete_json("s", "u")


@pytest.mark.parametrize("wrapper", [
    "```json\n{0}\n```",
    "```JSON\n{0}\n```",
    "```\n{0}\n```",
    "  ```json\n{0}\n```  ",
])
def test_complete_json_strips_markdown_fences(wrapper):
    inner = '{"fields": [{"key": "X", "value": "Y"}]}'

    def handler(request: httpx.Request) -> httpx.Response:
        return httpx.Response(200, json=_ok_response(wrapper.format(inner)))

    client = _client_with(handler)
    out = client.complete_json("s", "u")
    assert out == {"fields": [{"key": "X", "value": "Y"}]}


def test_max_tokens_is_forwarded_when_specified():
    captured: dict = {}

    def handler(request: httpx.Request) -> httpx.Response:
        captured["body"] = json.loads(request.content.decode())
        return httpx.Response(200, json=_ok_response('{"x": 1}'))

    client = _client_with(handler)
    client.complete_json("s", "u", max_tokens=512)
    assert captured["body"]["max_tokens"] == 512


def test_max_tokens_omitted_when_none():
    captured: dict = {}

    def handler(request: httpx.Request) -> httpx.Response:
        captured["body"] = json.loads(request.content.decode())
        return httpx.Response(200, json=_ok_response('{"x": 1}'))

    client = _client_with(handler)
    client.complete_json("s", "u")
    assert "max_tokens" not in captured["body"]


def test_network_error_raises():
    def handler(request: httpx.Request) -> httpx.Response:
        raise httpx.ConnectError("dns fail")

    client = _client_with(handler)
    with pytest.raises(LLMError, match="request failed"):
        client.complete_json("s", "u")
