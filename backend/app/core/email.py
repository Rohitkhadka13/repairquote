from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class EmailMessage:
    to: str
    subject: str
    text_body: str


class EmailSenderError(RuntimeError):
    """Raised when transactional email is requested without a provider."""


class EmailSender(Protocol):
    def send(self, message: EmailMessage) -> None: ...


class UnconfiguredEmailSender:
    """Refuses to send until an email provider is deliberately configured.

    Password reset and email verification endpoints remain disabled until a
    transactional provider exists.
    """

    def send(self, message: EmailMessage) -> None:
        raise EmailSenderError("Transactional email is not configured")
