"""
auth モジュールの pytest テスト

学習用として平文保存の挙動も検証する（本番コードでは行わないこと）。
"""
from __future__ import annotations

import pytest

import auth


@pytest.fixture(autouse=True)
def _clean_auth() -> None:
    """各テストの前後でユーザーデータをクリアする。"""
    auth.reset_store()
    yield
    auth.reset_store()


def test_register_success() -> None:
    ok, msg = auth.register("alice", "secret123")
    assert ok is True
    assert msg == "登録が完了しました。"


def test_register_duplicate() -> None:
    auth.register("alice", "a")
    ok, msg = auth.register("alice", "b")
    assert ok is False
    assert msg == "すでに登録済みのユーザー名です。"


def test_register_empty_fields() -> None:
    ok, msg = auth.register("", "x")
    assert ok is False
    assert msg == "ユーザー名とパスワードは必須です。"
    ok, msg = auth.register("x", "")
    assert ok is False
    assert msg == "ユーザー名とパスワードは必須です。"
    ok, msg = auth.register("", "")
    assert ok is False
    assert msg == "ユーザー名とパスワードは必須です。"


def test_login_success() -> None:
    auth.register("bob", "mypass")
    ok, msg = auth.login("bob", "mypass")
    assert ok is True
    assert msg == "ログインに成功しました。"


def test_login_wrong_password() -> None:
    auth.register("bob", "mypass")
    ok, msg = auth.login("bob", "other")
    assert ok is False
    assert msg == "パスワードが一致しません。"


def test_login_unknown_user() -> None:
    ok, msg = auth.login("nobody", "x")
    assert ok is False
    assert msg == "ユーザーが見つかりません。"


def test_get_user_found() -> None:
    auth.register("dave", "pw")
    user = auth.get_user("dave")
    assert user is not None
    assert user["password"] == "pw"


def test_get_user_not_found() -> None:
    assert auth.get_user("nonexistent") is None


def test_password_stored_plaintext_learning_example() -> None:
    """
    教材用: パスワードがハッシュされていない（平文で保持されている）ことを確認する。
    実装の脆弱性のデモであり、安全な設計ではない。
    """
    raw = "MyPlainPassword"
    auth.register("carol", raw)
    user = auth.get_user("carol")
    assert user is not None
    assert user["password"] == raw
