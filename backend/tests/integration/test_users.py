from collections.abc import Callable

from fastapi.testclient import TestClient

from tests.integration.auth_helpers import DEFAULT_PASSWORD

API = "/api/v1"


def test_update_profile_normalizes_fields_and_cannot_change_email(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    auth = register_user()
    headers = auth_header(auth)

    response = client.patch(
        f"{API}/users/me",
        headers=headers,
        json={
            "full_name": "  Sita Sharma  ",
            "phone": "9800000000",
            "email": "attacker@example.com",
        },
    )

    assert response.status_code == 422
    assert response.json()["errors"][0]["field"] == "email"

    updated = client.patch(
        f"{API}/users/me",
        headers=headers,
        json={"full_name": "  Sita Sharma  ", "phone": "9800000000"},
    )
    assert updated.status_code == 200
    body = updated.json()
    assert body["full_name"] == "Sita Sharma"
    assert body["phone"] == "+9779800000000"
    assert body["email"] == "consumer@example.com"

    cleared = client.patch(
        f"{API}/users/me",
        headers=headers,
        json={"phone": None},
    )
    assert cleared.status_code == 200
    assert cleared.json()["phone"] is None


def test_update_profile_rejects_a_null_name(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    auth = register_user()

    response = client.patch(
        f"{API}/users/me",
        headers=auth_header(auth),
        json={"full_name": None},
    )

    assert response.status_code == 422


def test_change_password_revokes_sessions_and_switches_credentials(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    auth = register_user()
    new_password = "a new and longer password"

    changed = client.post(
        f"{API}/users/me/change-password",
        headers=auth_header(auth),
        json={
            "current_password": DEFAULT_PASSWORD,
            "new_password": new_password,
        },
    )
    assert changed.status_code == 204

    revoked = client.post(
        f"{API}/auth/refresh",
        json={"refresh_token": auth["refresh_token"]},
    )
    assert revoked.status_code == 401

    old_login = client.post(
        f"{API}/auth/login",
        json={"email": "consumer@example.com", "password": DEFAULT_PASSWORD},
    )
    assert old_login.status_code == 401

    new_login = client.post(
        f"{API}/auth/login",
        json={"email": "consumer@example.com", "password": new_password},
    )
    assert new_login.status_code == 200


def test_change_password_rejects_a_wrong_current_password(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    auth = register_user()

    response = client.post(
        f"{API}/users/me/change-password",
        headers=auth_header(auth),
        json={
            "current_password": "wrong password",
            "new_password": "a new and longer password",
        },
    )

    assert response.status_code == 400
    assert response.json()["detail"] == "Current password is incorrect."


def test_change_password_rejects_reusing_the_same_password(
    client: TestClient,
    register_user: Callable[..., dict[str, object]],
    auth_header: Callable[[dict[str, object]], dict[str, str]],
) -> None:
    auth = register_user()

    response = client.post(
        f"{API}/users/me/change-password",
        headers=auth_header(auth),
        json={
            "current_password": DEFAULT_PASSWORD,
            "new_password": DEFAULT_PASSWORD,
        },
    )

    assert response.status_code == 422
