"""
サンプル EC Web アプリのエントリポイント（Flask）

auth / product / cart モジュールを組み合わせた最小の REST 風 API と
トップページを提供する。学習用のため認証はセッションではなく
リクエストボディの username をそのまま使う簡略実装とする。
"""
from __future__ import annotations

import json

from flask import Flask, jsonify, request

import auth
import cart
import product

app = Flask(__name__)


@app.route("/")
def index() -> str:
    """簡単な説明ページ。"""
    return (
        "<h1>sample_ec_app</h1>"
        "<p>API: POST /register, POST /login, GET /products, "
        "GET /products/&lt;id&gt;, POST /cart/add, POST /cart/remove, GET /cart</p>"
    )


@app.post("/register")
def register() -> tuple:
    """ユーザー登録（JSON: username, password）。"""
    data = request.get_json(silent=True) or {}
    ok, msg = auth.register(data.get("username", ""), data.get("password", ""))
    return jsonify({"ok": ok, "message": msg}), (200 if ok else 400)


@app.post("/login")
def login() -> tuple:
    """ログイン（JSON: username, password）。"""
    data = request.get_json(silent=True) or {}
    ok, msg = auth.login(data.get("username", ""), data.get("password", ""))
    return jsonify({"ok": ok, "message": msg}), (200 if ok else 401)


@app.get("/products")
def products_list() -> tuple:
    """商品一覧。"""
    items = product.list_products()
    return jsonify({"products": items}), 200


@app.get("/products/<int:product_id>")
def products_detail(product_id: int) -> tuple:
    """商品詳細。"""
    item = product.get_product(product_id)
    if item is None:
        return jsonify({"error": "not found"}), 404
    return jsonify(item), 200


@app.post("/cart/add")
def cart_add() -> tuple:
    """カート追加（JSON: username, product_id）。"""
    data = request.get_json(silent=True) or {}
    username = data.get("username", "")
    pid = data.get("product_id")
    if pid is None:
        return jsonify({"ok": False, "message": "product_id が必要です。"}), 400
    try:
        product_id = int(pid)
    except (TypeError, ValueError):
        return jsonify({"ok": False, "message": "product_id は整数です。"}), 400
    ok, msg = cart.add_item(username, product_id)
    return jsonify({"ok": ok, "message": msg}), (200 if ok else 400)


@app.post("/cart/remove")
def cart_remove() -> tuple:
    """カートから1件削除（JSON: username, product_id）。"""
    data = request.get_json(silent=True) or {}
    username = data.get("username", "")
    pid = data.get("product_id")
    if pid is None:
        return jsonify({"ok": False, "message": "product_id が必要です。"}), 400
    try:
        product_id = int(pid)
    except (TypeError, ValueError):
        return jsonify({"ok": False, "message": "product_id は整数です。"}), 400
    ok, msg = cart.remove_item(username, product_id)
    return jsonify({"ok": ok, "message": msg}), (200 if ok else 400)


@app.get("/cart")
def cart_get() -> tuple:
    """カート内容（クエリ: username）。"""
    username = request.args.get("username", "")
    items = cart.get_cart(username)
    return jsonify({"username": username, "product_ids": items}), 200


if __name__ == "__main__":
    # 開発用: 本番では WSGI サーバと DEBUG=False を使うこと
    app.run(host="127.0.0.1", port=5000, debug=True)
