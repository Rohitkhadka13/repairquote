import pytest

from app.core.rate_limit import RateLimiter


def test_rate_limiter_allows_limit_then_reports_retry(monkeypatch: pytest.MonkeyPatch) -> None:
    now = 1_000.0
    monkeypatch.setattr("app.core.rate_limit.time.monotonic", lambda: now)
    limiter = RateLimiter()

    assert limiter.hit("login:1.2.3.4", limit=3, window_seconds=60) is None
    assert limiter.hit("login:1.2.3.4", limit=3, window_seconds=60) is None
    assert limiter.hit("login:1.2.3.4", limit=3, window_seconds=60) is None
    assert limiter.hit("login:1.2.3.4", limit=3, window_seconds=60) == 60

    now = 1_030.0
    assert limiter.hit("login:1.2.3.4", limit=3, window_seconds=60) == 30

    now = 1_061.0
    assert limiter.hit("login:1.2.3.4", limit=3, window_seconds=60) is None


def test_rate_limiter_is_scoped_by_key(monkeypatch: pytest.MonkeyPatch) -> None:
    now = 500.0
    monkeypatch.setattr("app.core.rate_limit.time.monotonic", lambda: now)
    limiter = RateLimiter()

    assert limiter.hit("login:a", limit=1, window_seconds=60) is None
    assert limiter.hit("login:a", limit=1, window_seconds=60) == 60
    assert limiter.hit("login:b", limit=1, window_seconds=60) is None

    limiter.clear()
    assert limiter.hit("login:a", limit=1, window_seconds=60) is None
