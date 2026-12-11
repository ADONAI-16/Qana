
"""
Setup test database for QaNa testing.
"""

import os
import sys

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

load_dotenv(override=False)

TEST_DB_NAME = "qana_test_db"


def get_required_env(name: str) -> str:
    value = os.getenv(name)

    if value is None or not value.strip():
        raise RuntimeError(
            f"Missing required environment variable: {name}"
        )

    return value


def setup_test_database():
    """Create and initialize the test database."""

    db_user = get_required_env("DB_USER")
    db_password = get_required_env("DB_PASSWORD")
    db_host = get_required_env("DB_HOST")
    db_name = get_required_env("DB_NAME")

    try:
        db_port = int(os.getenv("DB_PORT", "5432").strip())
    except ValueError:
        raise RuntimeError("DB_PORT must be a valid integer.")

    if not 1 <= db_port <= 65535:
        raise RuntimeError("DB_PORT must be between 1 and 65535.")

    if db_name == TEST_DB_NAME:
        raise RuntimeError(
            "Production database and test database cannot be identical."
        )

    # Connect to PostgreSQL maintenance database.
    admin_url = URL.create(
        drivername="postgresql+psycopg",
        username=db_user,
        password=db_password,
        host=db_host,
        port=db_port,
        database="postgres",
    )

    engine = create_engine(
        admin_url,
        isolation_level="AUTOCOMMIT"
    )

    try:
        with engine.connect() as conn:
            result = conn.execute(
                text(
                    "SELECT 1 FROM pg_database WHERE datname = :dbname"
                ),
                {"dbname": TEST_DB_NAME}
            )

            if result.scalar():
                print(f"Test database '{TEST_DB_NAME}' already exists")
            else:
                conn.execute(
                    text(f'CREATE DATABASE "{TEST_DB_NAME}"')
                )
                print(f"Created test database '{TEST_DB_NAME}'")

    finally:
        engine.dispose()

    # Import application metadata.
    from database import Base
    import models

    # Connect specifically to the test database.
    test_url = URL.create(
        drivername="postgresql+psycopg",
        username=db_user,
        password=db_password,
        host=db_host,
        port=db_port,
        database=TEST_DB_NAME,
    )

    test_engine = create_engine(test_url)

    try:
        with test_engine.connect() as conn:
            connected_db = conn.execute(
                text("SELECT current_database()")
            ).scalar()

            if connected_db != TEST_DB_NAME:
                print("ERROR: Connected to the wrong database.")
                return False

            print(f"Connected to test database: {connected_db}")

        Base.metadata.create_all(bind=test_engine)
        print("Created tables in test database")

        return True

    finally:
        test_engine.dispose()


if __name__ == "__main__":
    success = setup_test_database()
    sys.exit(0 if success else 1)
