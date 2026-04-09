"""
Flask アプリ（main）の API 結合テスト

test_client でルーティング・JSON・ステータスコードを検証する。
"""
from __future__ import annotations

import json

import pytest

import auth
import cart
import main
import product


@pytest.fixture(autouse=True)
def _reset_all_stores() -> None:
    """各テストでインメモリストアを初期化する。"""
    auth.reset_store()
    cart.reset_store()
    product.reset_store()
    yield
    auth.reset_store()
    cart.reset_store()
    product.reset_store()


@pytest.fixture
def client():
    """Flask テストクライアント。"""
    main.app.config["TESTING"] = True
    return main.app.test_client()


def test_index_returns_html(client) -> None:
    r = client.get("/")
    assert r.status_code == 200
    assert b"sample_ec_app" in r.data


def test_register_success_json(client) -> None:
    r = client.post(
        "/register",
        data=json.dumps({"username": "alice", "password": "secret"}),
        content_type="application/json",
    )
    assert r.status_code == 200
    data = r.get_json()
    assert data["ok"] is True


def test_register_duplicate_returns_400(client) -> None:
    client.post(
        "/register",
        data=json.dumps({"username": "alice", "password": "a"}),
        content_type="application/json",
    )
    r = client.post(
        "/register",
        data=json.dumps({"username": "alice", "password": "b"}),
        content_type="application/json",
    )
    assert r.status_code == 400
    assert r.get_json()["ok"] is False


def test_register_empty_body_defaults(client) -> None:
    r = client.post("/register", data=json.dumps({}), content_type="application/json")
    assert r.status_code == 400


def test_login_success_and_failure(client) -> None:
    client.post(
        "/register",
        data=json.dumps({"username": "bob", "password": "p"}),
        content_type="application/json",
    )
    ok_r = client.post(
        "/login",
        data=json.dumps({"username": "bob", "password": "p"}),
        content_type="application/json",
    )
    assert ok_r.status_code == 200
    assert ok_r.get_json()["ok"] is True

    bad_r = client.post(
        "/login",
        data=json.dumps({"username": "bob", "password": "wrong"}),
        content_type="application/json",
    )
    assert bad_r.status_code == 401


def test_products_list(client) -> None:
    r = client.get("/products")
    assert r.status_code == 200
    body = r.get_json()
    assert "products" in body
    assert len(body["products"]) >= 1


def test_product_detail_found(client) -> None:
    r = client.get("/products/1")
    assert r.status_code == 200
    assert r.get_json()["id"] == 1


def test_product_detail_not_found(client) -> None:
    r = client.get("/products/99999")
    assert r.status_code == 404


def test_cart_add_and_get(client) -> None:
    client.post(
        "/register",
        data=json.dumps({"username": "u", "password": "x"}),
        content_type="application/json",
    )
    add_r = client.post(
        "/cart/add",
        data=json.dumps({"username": "u", "product_id": 1}),
        content_type="application/json",
    )
    assert add_r.status_code == 200
    assert add_r.get_json()["ok"] is True

    cart_r = client.get("/cart?username=u")
    assert cart_r.status_code == 200
    assert cart_r.get_json()["product_ids"] == [1]


def test_cart_add_missing_product_id(client) -> None:
    r = client.post(
        "/cart/add",
        data=json.dumps({"username": "u"}),
        content_type="application/json",
    )
    assert r.status_code == 400
    assert "product_id" in r.get_json()["message"]


def test_cart_add_invalid_product_id(client) -> None:
    r = client.post(
        "/cart/add",
        data=json.dumps({"username": "u", "product_id": "not-int"}),
        content_type="application/json",
    )
    assert r.status_code == 400


def test_cart_remove(client) -> None:
    client.post(
        "/cart/add",
        data=json.dumps({"username": "v", "product_id": 1}),
        content_type="application/json",
    )
    client.post(
        "/cart/add",
        data=json.dumps({"username": "v", "product_id": 2}),
        content_type="application/json",
    )
    rem = client.post(
        "/cart/remove",
        data=json.dumps({"username": "v", "product_id": 1}),
        content_type="application/json",
    )
    assert rem.status_code == 200
    assert rem.get_json()["ok"] is True
    assert client.get("/cart?username=v").get_json()["product_ids"] == [2]
