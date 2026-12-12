import re

_PHONE_SEPARATORS = re.compile(r"[\s\-().]")
_NEPAL_MOBILE = re.compile(r"^\+9779[6-8]\d{8}$")
_E164 = re.compile(r"^\+[1-9]\d{7,14}$")


def normalize_phone(value: str | None) -> str | None:
    """Normalizes a phone number to E.164, using Nepal as the default region.

    Empty values become ``None``. Nepal mobile numbers are accepted with a
    ``+977`` prefix, a ``977`` prefix, a leading trunk ``0``, or as a plain
    10-digit national number. Other numbers must already include a ``+``
    country code.
    """

    if value is None:
        return None

    trimmed = value.strip()
    if not trimmed:
        return None

    compact = _PHONE_SEPARATORS.sub("", trimmed)
    if compact.startswith("+"):
        normalized = compact
    elif compact.startswith("977") and len(compact) == 13:
        normalized = f"+{compact}"
    elif compact.startswith("0") and len(compact) == 11:
        normalized = f"+977{compact[1:]}"
    elif len(compact) == 10 and compact.startswith("9"):
        normalized = f"+977{compact}"
    else:
        raise ValueError("must be a valid phone number in E.164 format")

    if _NEPAL_MOBILE.fullmatch(normalized):
        return normalized
    if normalized.startswith("+977"):
        raise ValueError("must be a valid Nepal mobile number")
    if not _E164.fullmatch(normalized):
        raise ValueError("must be a valid phone number in E.164 format")
    return normalized
