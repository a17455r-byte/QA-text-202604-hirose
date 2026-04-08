"""
product モジュールの pytest テスト
"""
from __future__ import annotations

import pytest

import product


@pytest.fixture(autouse=True)
def _reset_products() -> None:
    """テストごとに商品データを初期状態に戻す。"""
    product.reset_store()
    yield
    product.reset_store()


def test_list_products_count_and_order() -> None:
    items = product.list_products()
    assert len(items) >= 3
    ids = [p["id"] for p in items]
    assert ids == sorted(ids)


def test_get_product_found() -> None:
    p = product.get_product(1)
    assert p is not None
    assert p["name"]
    assert "price" in p


def test_get_product_not_found() -> None:
    assert product.get_product(99999) is None


def test_list_contains_keys() -> None:
    for p in product.list_products():
        assert set(p.keys()) >= {"id", "name", "price", "description"}
