import math
import time
from collections import deque
from collections.abc import Callable
from threading import Lock

from fastapi import Request

from app.core.errors import AppError


class RateLimiter:
    """A small per-process fixed-window limiter for the MVP.

    Production also applies proxy-level limits. Account lockouts are persisted
    in PostgreSQL; this limiter covers per-IP request bursts.
    """

    def __init__(self) -> None:
        self._events: dict[str, deque[float]] = {}
        self._lock = Lock()

    def hit(self, key: str, *, limit: int, window_seconds: int) -> int | None:
        """Records a hit or returns the number of seconds until retry."""

        now = time.monotonic()
        cutoff = now - window_seconds
        with self._lock:
            events = self._events.setdefault(key, deque())
            while events and events[0] <= cutoff:
                events.popleft()
            if len(events) >= limit:
                return max(1, math.ceil(events[0] + window_seconds - now))
            events.append(now)
            return None

    def clear(self) -> None:
        with self._lock:
            self._events.clear()


def rate_limit(scope: str, *, limit: int, window_seconds: int) -> Callable[[Request], None]:
    """Builds a FastAPI dependency that throttles by client IP."""

    def dependency(request: Request) -> None:
        client_ip = request.client.host if request.client is not None else "unknown"
        limiter: RateLimiter = request.app.state.rate_limiter
        retry_after = limiter.hit(
            f"{scope}:{client_ip}",
            limit=limit,
            window_seconds=window_seconds,
        )
        if retry_after is not None:
            raise AppError(
                status_code=429,
                error_type="rate-limited",
                title="Too many requests",
                detail="Too many attempts. Try again later.",
                headers={"Retry-After": str(retry_after)},
            )

    return dependency
