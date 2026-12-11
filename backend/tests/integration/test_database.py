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
