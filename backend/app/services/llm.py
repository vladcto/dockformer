"""Тонкий клиент к OpenRouter (OpenAI-совместимый API)."""
from __future__ import annotations

import json
import logging
import re
from typing import Any

import httpx

logger = logging.getLogger(__name__)


class LLMError(RuntimeError):
    pass


# Модель иногда оборачивает JSON в ```json ... ``` несмотря на response_format=json_object.
# Стрипаем такую обёртку перед json.loads.
_FENCE_RE = re.compile(r"^```[a-zA-Z]*\s*\n?(.*?)\n?```\s*$", re.DOTALL)


def _unwrap_fence(s: str) -> str:
    s = s.strip()
    m = _FENCE_RE.match(s)
    return m.group(1).strip() if m else s


class OpenRouterClient:
    def __init__(
        self,
        api_key: str,
        base_url: str = "https://openrouter.ai/api/v1",
        model: str = "anthropic/claude-sonnet-4.6",
        timeout: float = 60.0,
        transport: httpx.BaseTransport | None = None,
    ) -> None:
        self._api_key = api_key
        self._base_url = base_url.rstrip("/")
        self._model = model
        self._timeout = timeout
        self._transport = transport

    def _client(self) -> httpx.Client:
        return httpx.Client(
            timeout=self._timeout,
            transport=self._transport,
            headers={
                "Authorization": f"Bearer {self._api_key}",
                "Content-Type": "application/json",
                "HTTP-Referer": "https://github.com/doc2form",
                "X-Title": "Doc2Form",
            },
        )

    def complete_json(
        self, system: str, user: str, max_tokens: int | None = None
    ) -> dict[str, Any]:
        """Запросить у LLM JSON-объект. Возвращает уже распарсенный dict.

        max_tokens — явный лимит ответа. Обязательно для OpenRouter: без него он
        резервирует под максимум модели (~64K) и упирается в лимит кредитов.
        """
        body: dict[str, Any] = {
            "model": self._model,
            "temperature": 0.0,
            "response_format": {"type": "json_object"},
            "messages": [
                {"role": "system", "content": system},
                {"role": "user", "content": user},
            ],
        }
        if max_tokens is not None:
            body["max_tokens"] = max_tokens
        url = f"{self._base_url}/chat/completions"
        try:
            with self._client() as client:
                resp = client.post(url, json=body)
        except httpx.HTTPError as e:
            raise LLMError(f"OpenRouter request failed: {e}") from e

        if resp.status_code >= 400:
            raise LLMError(f"OpenRouter HTTP {resp.status_code}: {resp.text[:500]}")

        try:
            payload = resp.json()
            content = payload["choices"][0]["message"]["content"]
        except (ValueError, KeyError, IndexError, TypeError) as e:
            raise LLMError(f"OpenRouter unexpected response shape: {e}") from e

        unwrapped = _unwrap_fence(content)
        try:
            parsed = json.loads(unwrapped)
        except json.JSONDecodeError as e:
            raise LLMError(f"LLM returned non-JSON content: {content[:200]}") from e

        if not isinstance(parsed, dict):
            raise LLMError(f"LLM returned non-object JSON: {type(parsed).__name__}")
        return parsed

