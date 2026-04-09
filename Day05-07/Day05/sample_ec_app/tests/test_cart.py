"""
cart モジュールの pytest テスト
"""
from __future__ import annotations

import pytest

import cart


@pytest.fixture(autouse=True)
def _clean_cart() -> None:
    cart.reset_store()
    yield
    cart.reset_store()


def test_add_and_get_cart() -> None:
    assert cart.add_item("user1", 101)[0] is True
    assert cart.add_item("user1", 102)[0] is True
    assert cart.get_cart("user1") == [101, 102]


def test_cart_isolated_per_user() -> None:
    cart.add_item("a", 1)
    cart.add_item("b", 2)
    assert cart.get_cart("a") == [1]
    assert cart.get_cart("b") == [2]


def test_remove_item_success() -> None:
    cart.add_item("u", 10)
    cart.add_item("u", 20)
    ok, msg = cart.remove_item("u", 10)
    assert ok is True
    assert cart.get_cart("u") == [20]


def test_remove_item_not_in_cart() -> None:
    cart.add_item("u", 1)
    ok, _ = cart.remove_item("u", 999)
    assert ok is False


def test_remove_empty_cart() -> None:
    ok, _ = cart.remove_item("empty_user", 1)
    assert ok is False


def test_add_requires_username() -> None:
    assert cart.add_item("", 1)[0] is False
