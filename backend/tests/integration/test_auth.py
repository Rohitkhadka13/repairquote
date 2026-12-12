from collections.abc import Callable

from fastapi import FastAPI
from fastapi.testclient import TestClient
from httpx2 import Response
from sqlalchemy import select

from app.core.security import hash_refresh_token
from app.modules.users.models import RefreshToken, User, UserStatus
from tests.integration.auth_helpers import DEFAULT_PASSWORD

API = "/api/v1"


def _assert_generic_login_error(response: Response) -> None:
    assert response.status_code == 401
    assert response.json()["detail"] == "Email or password is incorrect."
    assert "consumer@example.com" not in response.text


def test_register_returns_tokens_and_normalizes_identity(
    client: TestClient,
) -> None:
    response = client.post(
        f"{API}/auth/register",
        json={
            "full_name": "  Sita Sharma  ",
            "email": "  SITA@Example.COM ",
            "password": DEFAULT_PASSWORD,
            "phone": "9812345678",
        },
    )

    assert response.status_code == 201
    body = response.json()
    assert body["token_type"] == "bearer"
    assert body["expires_in"] == 900
    assert body["refresh_expires_in"] == 2_592_000
    assert body["access_token"]
    assert body["refresh_token"]
    assert body["user"]["email"] == "sita@example.com"
    assert body["user"]["full_name"] == "Sita Sharma"
    assert body["user"]["phone"] == "+9779812345678"
    assert "password" not in response.text
    assert "password_hash" not in response.text


def test_register_rejects_duplicate_email_case_insensitively(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
) -> None:
    register_user(email="sita@example.com")

    response = client.post(
        f"{API}/auth/register",
        json={
            "full_name": "Another Person",
            "email": "SITA@example.com",
            "password": DEFAULT_PASSWORD,
        },
    )

    assert response.status_code == 409
    assert response.json()["type"] == "urn:repairquote:error:conflict"


def test_register_rejects_unknown_fields_and_weak_passwords(
    client: TestClient,
) -> None:
    response = client.post(
        f"{API}/auth/register",
        json={
            "full_name": "Sita Sharma",
            "email": "sita@example.com",
            "password": DEFAULT_PASSWORD,
            "is_platform_admin": True,
        },
    )
    assert response.status_code == 422
    assert response.json()["errors"][0]["field"] == "is_platform_admin"

    response = client.post(
        f"{API}/auth/register",
        json={
            "full_name": "Sita Sharma",
            "email": "sita@example.com",
            "password": "short",
        },
    )
    assert response.status_code == 422


def test_login_returns_a_new_session(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
) -> None:
    register_user()

    response = client.post(
        f"{API}/auth/login",
        json={"email": "CONSUMER@example.com", "password": DEFAULT_PASSWORD},
    )

    assert response.status_code == 200
    assert response.json()["user"]["email"] == "consumer@example.com"
    assert response.json()["refresh_token"]


def test_login_unknown_email_and_wrong_password_share_a_generic_error(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
) -> None:
    register_user()

    unknown = client.post(
        f"{API}/auth/login",
        json={"email": "nobody@example.com", "password": DEFAULT_PASSWORD},
    )
    wrong = client.post(
        f"{API}/auth/login",
        json={"email": "consumer@example.com", "password": "not the password"},
    )

    _assert_generic_login_error(unknown)
    _assert_generic_login_error(wrong)


def test_suspended_account_cannot_log_in_with_a_valid_password(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    app: FastAPI,
) -> None:
    register_user()
    with app.state.session_factory() as session:
        user = session.scalar(select(User).where(User.email == "consumer@example.com"))
        assert user is not None
        user.status = UserStatus.suspended.value
        session.commit()

    response = client.post(
        f"{API}/auth/login",
        json={"email": "consumer@example.com", "password": DEFAULT_PASSWORD},
    )

    assert response.status_code == 403
    assert response.json()["detail"] == "This account is suspended."


def test_me_requires_a_valid_access_token(client: TestClient) -> None:
    missing = client.get(f"{API}/auth/me")
    assert missing.status_code == 401
    assert missing.headers["www-authenticate"] == "Bearer"

    invalid = client.get(
        f"{API}/auth/me",
        headers={"Authorization": "Bearer not-a-token"},
    )
    assert invalid.status_code == 401


def test_me_returns_the_current_user_and_no_shop_summary(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    auth = register_user()

    response = client.get(f"{API}/auth/me", headers=auth_header(auth))

    assert response.status_code == 200
    body = response.json()
    assert body["user"]["email"] == "consumer@example.com"
    assert body["shop"] is None
    assert "password_hash" not in response.text


def test_refresh_rotates_and_reuse_revokes_the_family(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    app: FastAPI,
) -> None:
    auth = register_user()
    old_refresh = auth["refresh_token"]

    rotated = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": old_refresh},
    )
    assert rotated.status_code == 200
    new_auth = rotated.json()
    assert new_auth["refresh_token"] != old_refresh

    with app.state.session_factory() as session:
        tokens = session.scalars(select(RefreshToken)).all()
        assert len(tokens) == 2
        old_token = next(
            token for token in tokens if token.token_hash == hash_refresh_token(str(old_refresh))
        )
        new_token = next(
            token
            for token in tokens
            if token.token_hash == hash_refresh_token(str(new_auth["refresh_token"]))
        )
        assert old_token.revoked_at is not None
        assert old_token.replaced_by_id == new_token.id
        assert new_token.revoked_at is None
        assert all(token.token_hash != old_refresh for token in tokens)

    me = client.get(
        f"{API}/auth/me",
        headers={"Authorization": f"Bearer {new_auth['access_token']}"},
    )
    assert me.status_code == 200

    reused = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": old_refresh},
    )
    assert reused.status_code == 401

    revoked_family = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": new_auth["refresh_token"]},
    )
    assert revoked_family.status_code == 401


def test_refresh_rejects_an_unknown_token(client: TestClient) -> None:
    response = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": "x" * 64},
    )

    assert response.status_code == 401
    assert response.headers["www-authenticate"] == "Bearer"


def test_logout_revokes_the_current_family_and_is_idempotent(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
) -> None:
    auth = register_user()
    refresh_token = auth["refresh_token"]

    first = client.post(
        f"{API}/auth/logout",
        json={"refresh_token": refresh_token},
    )
    assert first.status_code == 204

    refresh = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": refresh_token},
    )
    assert refresh.status_code == 401

    second = client.post(
        f"{API}/auth/logout",
        json={"refresh_token": refresh_token},
    )
    assert second.status_code == 204


def test_logout_all_revokes_every_family(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    first = register_user()
    second = client.post(
        f"{API}/auth/login",
        json={"email": "consumer@example.com", "password": DEFAULT_PASSWORD},
    ).json()

    response = client.post(f"{API}/auth/logout-all", headers=auth_header(first))
    assert response.status_code == 204

    for token in (first["refresh_token"], second["refresh_token"]):
        assert (
            client.post(
                f"{API}/auth/refresh",
                json={"refresh_token": token},
            ).status_code
            == 401
        )


def test_suspension_takes_effect_for_existing_access_and_refresh_tokens(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
    app: FastAPI,
) -> None:
    auth = register_user()
    with app.state.session_factory() as session:
        user = session.scalar(select(User).where(User.email == "consumer@example.com"))
        assert user is not None
        user.status = UserStatus.suspended.value
        session.commit()

    me = client.get(f"{API}/auth/me", headers=auth_header(auth))
    assert me.status_code == 403

    refresh = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": auth["refresh_token"]},
    )
    assert refresh.status_code == 403


def test_login_lockout_is_progressive_and_returns_retry_after(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    app: FastAPI,
) -> None:
    register_user()

    for attempt in range(1, 6):
        response = client.post(
            f"{API}/auth/login",
            json={"email": "consumer@example.com", "password": "wrong password"},
        )
        assert response.status_code == (429 if attempt == 5 else 401)

    assert response.headers["retry-after"]

    app.state.rate_limiter.clear()
    locked = client.post(
        f"{API}/auth/login",
        json={"email": "consumer@example.com", "password": DEFAULT_PASSWORD},
    )
    assert locked.status_code == 429
    assert locked.headers["retry-after"]


def test_login_rate_limit_returns_429_with_retry_after(client: TestClient) -> None:
    for _ in range(5):
        response = client.post(
            f"{API}/auth/login",
            json={"email": "nobody@example.com", "password": "wrong password"},
        )
        assert response.status_code == 401

    limited = client.post(
        f"{API}/auth/login",
        json={"email": "nobody@example.com", "password": "wrong password"},
    )

    assert limited.status_code == 429
    assert limited.headers["retry-after"]
    assert limited.json()["type"] == "urn:repairquote:error:rate-limited"
