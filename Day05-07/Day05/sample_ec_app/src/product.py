"""
商品管理モジュール（ダミー実装）

インメモリで商品マスタを保持し、一覧取得と詳細取得を提供する。
実際の EC では DB や外部 API と連携する。
"""
from __future__ import annotations

from typing import Any

# サンプル商品データ（id -> 商品）
_products: dict[int, dict[str, Any]] = {
    1: {"id": 1, "name": "サンプルTシャツ", "price": 2980, "description": "綿100%の定番Tシャツ"},
    2: {"id": 2, "name": "ダミーマグカップ", "price": 1200, "description": "学習用のマグカップ"},
    3: {"id": 3, "name": "テストノート", "price": 350, "description": "A5サイズのノート"},
}


def list_products() -> list[dict[str, Any]]:
    """登録されている商品をすべて一覧で返す（価格の昇順）。"""
    items = list(_products.values())
    items.sort(key=lambda p: p["id"])
    return items


def get_product(product_id: int) -> dict[str, Any] | None:
    """
    商品IDで1件取得する。

    Args:
        product_id: 商品の一意なID

    Returns:
        商品辞書、存在しなければ None
    """
    return _products.get(product_id)


def reset_store() -> None:
    """テスト用: 商品ストアを初期データに戻す。"""
    global _products
    _products = {
        1: {"id": 1, "name": "サンプルTシャツ", "price": 2980, "description": "綿100%の定番Tシャツ"},
        2: {"id": 2, "name": "ダミーマグカップ", "price": 1200, "description": "学習用のマグカップ"},
        3: {"id": 3, "name": "テストノート", "price": 350, "description": "A5サイズのノート"},
    }
