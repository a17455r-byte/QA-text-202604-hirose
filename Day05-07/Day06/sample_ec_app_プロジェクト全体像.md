# `sample_ec_app` プロジェクトの全体像

学習用のミニ EC（電子商取引）サンプル。**Flask** で REST 風 API とトップページを提供し、**インメモリ**のダミーデータでユーザー登録・ログイン・商品参照・カート操作を試せる構成です。`auth.py` には教材用としてパスワード平文保存の意図的な脆弱性があります。

プロジェクト実体のパス: `Day05-07/Day05/sample_ec_app/`

---

## ディレクトリ構成（要点）

| パス | 役割 |
|------|------|
| `src/main.py` | Flask アプリ生成、ルーティング、JSON 入出力。`auth` / `product` / `cart` を呼び出す**入口** |
| `src/auth.py` | ユーザー登録・ログイン（インメモリ辞書、平文パスワード） |
| `src/product.py` | 商品マスタの一覧・詳細取得 |
| `src/cart.py` | ユーザー名ごとのカート（商品 ID リスト）の追加・削除・取得 |
| `tests/conftest.py` | `pytest` 実行時に `src` を `sys.path` に追加 |
| `tests/test_auth.py` | `auth` の単体テスト |
| `tests/test_product.py` | `product` の単体テスト |
| `tests/test_cart.py` | `cart` の単体テスト |
| `tests/test_main_api.py` | `main.app` の `test_client` による**HTTP 結合テスト** |
| `requirements.txt` | 依存: **Flask**（本番実行）、**pytest**（テスト） |
| `README.md` | セットアップ・起動方法・curl 例・注意事項 |

ビルド成果物やキャッシュ（`__pycache__`、`.pytest_cache` など）は教材の本質ではないためここでは省略する。

---

## 実行時のデータの流れ（概要）

1. クライアントが `main.py` が定義する URL に HTTP リクエストを送る。
2. ルートハンドラが JSON やクエリから `username` 等を取り出し、対応するモジュール関数を呼ぶ。
3. `auth` / `product` / `cart` はそれぞれ**モジュール内のグローバル辞書**を更新・参照する（DB なし）。
4. `cart` は**商品の存在確認のために `product` を import していない**（存在しない ID もカートに入りうる設計）。商品の有無を厳密に結びつけるのは API レイヤや将来の拡張の余地として残っている。

---

## ファイル間の依存関係（ソースコード）

`auth`・`product`・`cart` は**互いに import しない**。結合は `main.py` が一手に担う。

```mermaid
flowchart TB
  Flask_pkg["Flask（外部パッケージ）"]

  subgraph src["src/"]
    main["main.py\nルーティング・JSON"]
    auth["auth.py\n登録・ログイン"]
    product["product.py\n商品一覧・詳細"]
    cart["cart.py\nカート操作"]
  end

  Flask_pkg --> main
  main --> auth
  main --> product
  main --> cart
```

---

## テストと `src` の対応

`pytest` が `tests/` を収集する。`conftest.py` は全テストの前処理として `src` を import 可能にする。

```mermaid
flowchart TB
  pytest_pkg["pytest（外部パッケージ）"]

  subgraph tests["tests/"]
    conftest["conftest.py\nsys.path に src 追加"]
    ta["test_auth.py"]
    tp["test_product.py"]
    tc["test_cart.py"]
    tm["test_main_api.py\nFlask test_client"]
  end

  subgraph src["src/"]
    main["main.py"]
    auth["auth.py"]
    product["product.py"]
    cart["cart.py"]
  end

  pytest_pkg --> conftest
  pytest_pkg --> ta
  pytest_pkg --> tp
  pytest_pkg --> tc
  pytest_pkg --> tm

  conftest -.->|import パス| ta
  conftest -.->|import パス| tp
  conftest -.->|import パス| tc
  conftest -.->|import パス| tm

  ta --> auth
  tp --> product
  tc --> cart
  tm --> main
  tm --> auth
  tm --> product
  tm --> cart
```

`test_main_api.py` は結合テストのため `main` に加え、各ストアを初期化する目的で `auth` / `cart` / `product` の `reset_store` も直接 import している。

---

## 一覧図（プロジェクト全体の見取り図）

```mermaid
flowchart LR
  subgraph ext["外部"]
    Flask["Flask"]
    Pytest["pytest"]
  end

  subgraph app["アプリケーション層"]
    main["main.py"]
  end

  subgraph domain["ドメインモジュール（相互独立）"]
    auth["auth.py"]
    product["product.py"]
    cart["cart.py"]
  end

  subgraph testlayer["テスト"]
    conf["conftest.py"]
    tests["test_*.py"]
  end

  Flask --> main
  main --> auth
  main --> product
  main --> cart

  Pytest --> conf
  Pytest --> tests
  conf -.-> tests
  tests --> auth
  tests --> product
  tests --> cart
  tests --> main
```

---

## 参照

詳細な起動手順・curl 例は `sample_ec_app/README.md` を参照する。
