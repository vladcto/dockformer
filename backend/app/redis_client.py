import redis

from .config import settings

_client: redis.Redis | None = None


def get_redis() -> redis.Redis:
    global _client
    if _client is None:
        _client = redis.from_url(settings.redis_url, decode_responses=True)
    return _client


SESSION_PREFIX = "session:"


def store_session(token: str, user_id: int) -> None:
    ttl = settings.session_ttl_days * 24 * 3600
    get_redis().set(SESSION_PREFIX + token, str(user_id), ex=ttl)


def lookup_session(token: str) -> int | None:
    val = get_redis().get(SESSION_PREFIX + token)
    return int(val) if val else None


def drop_session(token: str) -> None:
    get_redis().delete(SESSION_PREFIX + token)
