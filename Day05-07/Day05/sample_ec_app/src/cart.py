"""
カートモジュール（ダミー実装）

ユーザー名ごとにカート（商品IDのリスト）をインメモリで保持する。
セッションや DB は使わず、学習用の最小構成とする。
"""
from __future__ import annotations

# ユーザー名 -> カート内の商品IDリスト（順序あり）
_carts: dict[str, list[int]] = {}


def _ensure_cart(username: str) -> list[int]:
    if username not in _carts:
        _carts[username] = []
    return _carts[username]


def add_item(username: str, product_id: int) -> tuple[bool, str]:
    """
    カートに商品を追加する。

    Args:
        username: カートの所有者（ログインユーザー名）
        product_id: 追加する商品ID

    Returns:
        (成功したか, メッセージ)
    """
    if not username:
        return False, "ユーザー名が必要です。"
    cart = _ensure_cart(username)
    cart.append(product_id)
    return True, "カートに追加しました。"


def remove_item(username: str, product_id: int) -> tuple[bool, str]:
    """
    カートから指定商品IDを1件削除する（複数入っている場合は先頭の1つだけ）。

    Args:
        username: カートの所有者
        product_id: 削除する商品ID

    Returns:
        (削除できたか, メッセージ)
    """
    cart = _carts.get(username)
    if not cart:
        return False, "カートが空です。"
    try:
        idx = cart.index(product_id)
    except ValueError:
        return False, "カートにその商品はありません。"
    cart.pop(idx)
    return True, "カートから削除しました。"


def get_cart(username: str) -> list[int]:
    """ユーザーのカート内容（商品IDのリスト）を返す。"""
    return list(_carts.get(username, []))


def reset_store() -> None:
    """テスト用: すべてのカートを空にする。"""
    _carts.clear()
