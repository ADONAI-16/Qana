
import pytest
import jwt

from datetime import datetime, timedelta, timezone

from security import (
    create_access_token,
    decode_access_token,
    SECRET_KEY,
    ALGORITHM,
)


def test_access_token_contains_correct_user_id():
    token = create_access_token(user_id=1)

    payload = decode_access_token(token)

    assert payload["sub"] == "1"
    assert "exp" in payload


def test_invalid_token_is_rejected():
    with pytest.raises(ValueError, match="Invalid or expired token"):
        decode_access_token("invalid.token.value")


def test_expired_token_is_rejected():
    expired_payload = {
        "sub": "1",
        "exp": datetime.now(timezone.utc) - timedelta(minutes=1)
    }

    expired_token = jwt.encode(
        expired_payload,
        SECRET_KEY,
        algorithm=ALGORITHM
    )

    with pytest.raises(ValueError, match="Invalid or expired token"):
        decode_access_token(expired_token)
