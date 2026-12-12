import pytest

from app.core.phone import normalize_phone


@pytest.mark.parametrize(
    ("raw", "expected"),
    [
        ("9812345678", "+9779812345678"),
        ("09812345678", "+9779812345678"),
        ("9779812345678", "+9779812345678"),
        ("+977 98-1234-5678", "+9779812345678"),
        ("+1 (415) 555-2671", "+14155552671"),
        ("   ", None),
        (None, None),
    ],
)
def test_normalize_phone_accepts_supported_forms(raw: str | None, expected: str | None) -> None:
    assert normalize_phone(raw) == expected


@pytest.mark.parametrize(
    "raw",
    [
        "12345",
        "981234567",  # too short
        "+977981234567",  # too short
        "+9771234567890",  # not a Nepal mobile prefix
        "4155552671",  # non-Nepal without a country code
        "+0123456789",
    ],
)
def test_normalize_phone_rejects_invalid_forms(raw: str) -> None:
    with pytest.raises(ValueError):
        normalize_phone(raw)
