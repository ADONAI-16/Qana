
import pytest

from security import hash_password, verify_password


def test_password_is_hashed():
    password = "qana123456"

    hashed = hash_password(password)

    assert hashed != password


def test_correct_password_is_verified():
    password = "qana123456"
    hashed = hash_password(password)

    assert verify_password(password, hashed) is True


def test_wrong_password_is_rejected():
    password = "qana123456"
    hashed = hash_password(password)

    assert verify_password("wrongpassword", hashed) is False
