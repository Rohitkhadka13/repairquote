import pytest
from sqlalchemy import text

from app.core.config import Settings
from app.db.session import create_database_engine


@pytest.mark.integration
def test_runtime_role_can_connect_and_query(test_settings: Settings) -> None:
    engine = create_database_engine(test_settings)
    try:
        with engine.connect() as connection:
            assert connection.execute(text("SELECT 1")).scalar_one() == 1
            current_user: str = connection.execute(text("SELECT current_user")).scalar_one()
        assert current_user == "repairquote_app"
    finally:
        engine.dispose()


@pytest.mark.integration
def test_runtime_role_cannot_create_schema_objects(test_settings: Settings) -> None:
    engine = create_database_engine(test_settings)
    try:
        with engine.connect() as connection:
            with pytest.raises(Exception, match="permission denied"):
                connection.execute(text("CREATE TABLE should_not_exist (id integer)"))
            connection.rollback()
    finally:
        engine.dispose()


@pytest.mark.integration
@pytest.mark.parametrize(
    "table",
    ("quote_status_history", "repair_request_status_history"),
)
def test_status_history_tables_are_append_only_for_runtime_role(
    test_settings: Settings,
    table: str,
) -> None:
    engine = create_database_engine(test_settings)
    try:
        with engine.connect() as connection:
            for privilege in ("SELECT", "INSERT"):
                assert (
                    connection.execute(
                        text("SELECT has_table_privilege(current_user, :table, :priv)"),
                        {"table": table, "priv": privilege},
                    ).scalar_one()
                    is True
                )
            for privilege in ("UPDATE", "DELETE", "TRUNCATE"):
                assert (
                    connection.execute(
                        text("SELECT has_table_privilege(current_user, :table, :priv)"),
                        {"table": table, "priv": privilege},
                    ).scalar_one()
                    is False
                )
            statements = (
                (
                    "UPDATE quote_status_history SET reason = 'tampered'",
                    "DELETE FROM quote_status_history",
                    "TRUNCATE TABLE quote_status_history",
                )
                if table == "quote_status_history"
                else (
                    "UPDATE repair_request_status_history SET reason = 'tampered'",
                    "DELETE FROM repair_request_status_history",
                    "TRUNCATE TABLE repair_request_status_history",
                )
            )
            for statement in statements:
                with pytest.raises(Exception, match="permission denied"):
                    connection.execute(text(statement))
                connection.rollback()
    finally:
        engine.dispose()
