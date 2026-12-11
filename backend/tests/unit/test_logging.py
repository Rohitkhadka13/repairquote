import io
import json
import logging

from app.core.logging import JsonFormatter, RequestIdFilter, request_id_var


def test_json_formatter_includes_request_id_and_safe_extras() -> None:
    stream = io.StringIO()
    handler = logging.StreamHandler(stream)
    handler.setFormatter(JsonFormatter())
    handler.addFilter(RequestIdFilter())

    logger = logging.getLogger("repairquote.tests.logging")
    logger.handlers = [handler]
    logger.setLevel(logging.INFO)
    logger.propagate = False

    token = request_id_var.set("req-test-123")
    try:
        logger.info(
            "request_completed",
            extra={
                "event": "http_request",
                "method": "GET",
                "path": "/healthz",
                "status_code": 200,
                "duration_ms": 1.2,
            },
        )
    finally:
        request_id_var.reset(token)

    payload = json.loads(stream.getvalue())
    assert payload["level"] == "INFO"
    assert payload["message"] == "request_completed"
    assert payload["request_id"] == "req-test-123"
    assert payload["event"] == "http_request"
    assert payload["method"] == "GET"
    assert payload["path"] == "/healthz"
    assert payload["status_code"] == 200
    assert payload["duration_ms"] == 1.2
    assert payload["timestamp"].endswith("Z")


def test_explicit_request_id_is_not_overwritten() -> None:
    record = logging.LogRecord(
        name="test",
        level=logging.INFO,
        pathname=__file__,
        lineno=1,
        msg="message",
        args=(),
        exc_info=None,
    )
    record.__dict__["request_id"] = "explicit-id"

    RequestIdFilter().filter(record)

    assert record.__dict__["request_id"] == "explicit-id"
