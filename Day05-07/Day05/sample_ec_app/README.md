# sample_ec_app — 学習用ミニ EC サンプル（Flask）

インメモリのダミーデータで、ユーザー登録・ログイン・商品参照・カート操作を
試せる最小構成の Web アプリです。**`auth.py` には教材用として、パスワードを
平文で保存する意図的な脆弱性**が含まれます。実運用ではハッシュ化（bcrypt 等）が必須です。

## 構成

| パス | 説明 |
|------|------|
| `src/main.py` | Flask アプリケーション本体・ルーティング |
| `src/auth.py` | 認証（登録・ログイン）※平文保存の悪い例 |
| `src/product.py` | 商品一覧・詳細 |
| `src/cart.py` | カートへの追加・削除 |
| `tests/` | `pytest` による各モジュールのテスト |
| `requirements.txt` | 依存パッケージ |
| `tests/conftest.py` | `src` を Python パスに追加（テスト用） |

## 前提

- Python 3.10 以降を推奨（型注解 `dict[str, ...]` 等を使用）
- ターミナルはCommand promptを使用する

## セットアップ

プロジェクトディレクトリで仮想環境の作成と依存インストールの例:

```bash
cd Day05-07/Day05/sample_ec_app
python -m venv .venv
```

**Windows (PowerShell):**

```powershell
.\.venv\Scripts\activate.bat
pip install -r requirements.txt
```

`python` が見つからない／Store 案内が出る場合は、`py -m venv .venv` のように **Python Launcher（`py`）** を使うか、[CONTRIBUTING.md](./CONTRIBUTING.md) の「Windows で `python` が…」を参照してください（PATH 修正後は **Cursor の再起動**が必要なことがあります）。

**macOS / Linux:**

```bash
source .venv/bin/activate
pip install -r requirements.txt
```

## 使い方

### アプリの起動

`src` をカレントにして `main.py` を実行します。

```bash
cd src
python main.py
```

ブラウザで `http://127.0.0.1:5000/` を開くと簡単な説明が表示されます。

### API の例（curl）

ユーザー登録:

```bash
curl -s -X POST http://127.0.0.1:5000/register -H "Content-Type: application/json" -d "{\"username\":\"alice\",\"password\":\"secret\"}"
```

ログイン:

```bash
curl -s -X POST http://127.0.0.1:5000/login -H "Content-Type: application/json" -d "{\"username\":\"alice\",\"password\":\"secret\"}"
```

商品一覧:

```bash
curl -s http://127.0.0.1:5000/products
```

商品詳細（ID=1）:

```bash
curl -s http://127.0.0.1:5000/products/1
```

カートに追加:

```bash
curl -s -X POST http://127.0.0.1:5000/cart/add -H "Content-Type: application/json" -d "{\"username\":\"alice\",\"product_id\":1}"
```

カート確認:

```bash
curl -s "http://127.0.0.1:5000/cart?username=alice"
```

### テストの実行

プロジェクトルート（`sample_ec_app`）で:
アプリは起動したまま別のターミナルで：
```bash
py -m pytest tests/
```

## 注意（セキュリティ）

- パスワードの平文保存・平文比較は **あくまで学習用** です。
- 本番サービスではパスワードハッシュ、HTTPS、セッション管理などを適切に実装してください。
