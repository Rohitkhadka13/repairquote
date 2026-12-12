import pytest

from app.core.email import EmailMessage, EmailSenderError, UnconfiguredEmailSender


def test_unconfigured_email_sender_refuses_to_send() -> None:
    sender = UnconfiguredEmailSender()

    with pytest.raises(EmailSenderError):
        sender.send(
            EmailMessage(
                to="consumer@example.com",
                subject="Test",
                text_body="Test body",
            )
        )
