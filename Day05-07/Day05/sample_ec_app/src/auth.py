"""
認証モジュール（学習用ダミー実装）

ユーザー登録・ログインの最低限の処理を提供する。
本番では絶対に行わないが、教材として「パスワードを平文で保存する」
脆弱性をあえて含めている。実サービスではハッシュ化（bcrypt 等）と
ソルトを必ず用いること。
"""
from __future__ import annotations

from typing import Any

# ユーザー名 -> ユーザー情報（password は平文保存 — 意図的な脆弱性）
_users: dict[str, dict[str, Any]] = {}


def register(username: str, password: str) -> tuple[bool, str]:
    """
    新規ユーザーを登録する。

    Args:
        username: ログインに使うユーザー名
        password: パスワード（平文のまま保存される — 学習用の悪い例）

    Returns:
        (成功したか, メッセージ)
    """
    if not username or not password:
        return False, "ユーザー名とパスワードは必須です。"
    if username in _users:
        return False, "すでに登録済みのユーザー名です。"
    # 脆弱性: パスワードをハッシュ化せずそのまま保存している
    _users[username] = {"password": password}
    return True, "登録が完了しました。"


def login(username: str, password: str) -> tuple[bool, str]:
    """
    ログイン検証を行う。平文同士の比較で判定している（上記脆弱性に対応）。

    Args:
        username: ユーザー名
        password: 入力されたパスワード

    Returns:
        (ログイン成功か, メッセージ)
    """
    user = _users.get(username)
    if user is None:
        return False, "ユーザーが見つかりません。"
    if user["password"] != password:
        return False, "パスワードが一致しません。"
    return True, "ログインに成功しました。"


def get_user(username: str) -> dict[str, Any] | None:
    """登録済みユーザー情報を取得する（パスワード含む — 学習用）。"""
    return _users.get(username)


def reset_store() -> None:
    """テスト用: インメモリのユーザーをすべて消す。"""
    _users.clear()
