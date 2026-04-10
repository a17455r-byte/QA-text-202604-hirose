# Contributing to `sample_ec_app`

`sample_ec_app` にコードやドキュメントの変更を加える開発者向けの手引きです。不明点は `README.md` とあわせて参照してください。

---

## 開発環境のセットアップ

### Python のバージョン

- **一般的な目安**: Python **3.8 以上**（Flask 3 系・pytest 8 系を使う際の互換性の参考下限）。
- **本プロジェクトの推奨・実質要件**: Python **3.10 以降**。`src` 配下では `dict[str, ...]` など **3.10 で導入された型ヒント構文**を使用しているため、3.9 以前ではそのままでは動作しません。

### 仮想環境と依存パッケージ

1. リポジトリ内のプロジェクトルート（この `sample_ec_app` ディレクトリ）に移動する。

   ```bash
   cd path/to/sample_ec_app
   ```

2. 仮想環境を作成する。

   ```bash
   python -m venv .venv
   ```

3. 仮想環境を有効化する。

   - **Windows (PowerShell)**

     ```powershell
     .\.venv\Scripts\activate.bat
     ```

   - **macOS / Linux**

     ```bash
     source .venv/bin/activate
     ```

4. 依存パッケージをインストールする。

   ```bash
   pip install -r requirements.txt
   ```

### `requirements.txt` に含まれるもの

| パッケージ | 用途 |
|------------|------|
| Flask（3.x） | Web アプリ本体（`src/main.py`） |
| pytest（8.x） | 単体テスト・結合テスト（`tests/`） |

開発時にコード品質ツール（`ruff`、`black`、`mypy` など）を追加する場合は、チーム合意のうえで `requirements-dev.txt` のような別ファイルに分けることを推奨します。

### アプリの起動確認

```bash
cd src
python main.py
```

ブラウザで `http://127.0.0.1:5000/` にアクセスし、トップページが表示されれば環境は概ね問題ありません。

---

## コーディング規約

### 基本方針

- **PEP 8**（[Style Guide for Python Code](https://peps.python.org/pep-0008/)）に準拠する。
- 既存ファイルのスタイル（インデント、引用符の使い方、import の並び）に合わせる。

### 命名規則

| 対象 | 規則 | 例 |
|------|------|-----|
| モジュール・パッケージ | 短く、小文字、必要なら `_` | `auth.py`, `main.py` |
| 関数・メソッド | `snake_case` | `register`, `list_products`, `get_cart` |
| 変数 | `snake_case` | `product_id`, `username` |
| 定数（モジュールレベル） | `UPPER_SNAKE_CASE` | 導入する場合は既存に合わせる |
| クラス | `PascalCase` | 本プロジェクトは関数中心だが、追加時はこの形 |

### 型ヒントと docstring

- 公開する関数には、既存モジュールに合わせて **型ヒント**と **docstring**（引数・戻り値の説明）を付ける。
- `from __future__ import annotations` を使う場合は、ファイル先頭のスタイルを既存に揃える。

### 文字列とメッセージ

- ユーザー向けメッセージや API の説明文は、既存どおり **日本語**でよい（学習用プロジェクトの方針）。
- コミットメッセージや本ドキュメントは、チームの言語に合わせる（日本語・英語いずれも可だが、リポジトリの慣習に従う）。

### セキュリティに関する注意

- `auth.py` の平文パスワードは **教材用の意図的な脆弱性**です。本番向けの改善を入れる場合は、`README.md` の注意書きと教材の目的を踏まえ、レビューで扱いを確認してください。

---

## テストの実行

### 前提

- カレントディレクトリは **`sample_ec_app`（プロジェクトルート）**。
- `tests/conftest.py` が `src` を `sys.path` に追加するため、**ルートから `pytest` を実行する**形が標準です。

### 基本的な実行

```bash
pytest tests/
```

特定ファイルだけ実行する例:

```bash
pytest tests/test_auth.py -v
```

### オプション例

- **詳細出力**: `pytest tests/ -v`
- **失敗時にデバッガ**: `pytest tests/ --pdb`（必要なときのみ）
- **マーカー**を導入している場合: `pytest tests/ -m "not slow"` など（現状未定義なら無視してよい）

### カバレッジの確認

本リポジトリの `requirements.txt` には **pytest-cov は含まれていません**。カバレッジを取る場合は、仮想環境で追加インストールします。

```bash
pip install pytest-cov
```

`src` 配下全体の例:

```bash
pytest tests/ --cov=src --cov-report=term-missing
```

モジュール単位の例（`src` をパスに載せているため、インポート名はトップレベルモジュール名）:

```bash
pytest tests/ --cov=auth --cov=product --cov=cart --cov=main --cov-report=term-missing
```

HTML レポート:

```bash
pytest tests/ --cov=auth --cov-report=html
```

### テストデータのリセット

- `auth` / `product` / `cart` はインメモリストアを持ちます。各 `test_*.py` の **fixture**（`reset_store` 等）でテスト間の汚染を防いでいます。新しいストアを追加する場合は、同様に **テスト用リセット関数**と **autouse または明示的 fixture** を検討してください。

---

## プルリクエストの手順

### ブランチ

1. 最新の `main`（またはチームの既定ブランチ）から作業ブランチを切る。

   ```bash
   git checkout main
   git pull origin main
   git checkout -b feature/short-description
   ```

2. ブランチ名の例（プロジェクトの慣習に合わせて調整）:
   - `feature/add-product-api`
   - `fix/cart-remove-edge-case`
   - `docs/update-readme`

### コミット

- **小さく、意味のある単位**でコミットする（1 コミットに無関係な変更を詰め込まない）。
- メッセージは **何をしたか** が一読で分かるようにする。

例（日本語）:

- `商品一覧APIのエラーレスポンスを統一`
- `test_auth: 空パスワードのログインケースを追加`

例（英語・接頭辞スタイル）:

- `feat: add stock field to product model`
- `test: extend main API tests for 404`

### プルリクエスト作成前のチェックリスト

- [ ] `pytest tests/` がローカルで成功する
- [ ] 不要なデバッグ出力・コメントアウトした死コードを残していない
- [ ] `README.md` や API の挙動を変えた場合はドキュメントを更新した
- [ ] セキュリティや互換性に影響する変更は PR 説明に明記した

### プルリクエスト本文に書くとよいこと

- **目的**（なぜこの変更が必要か）
- **変更内容の要約**
- **動作確認**（実行したコマンド、主要な手動確認）
- **関連 Issue / タスク**（あればリンク）

---

## トラブルシューティング

### `ModuleNotFoundError: No module named 'auth'`（または `main` / `flask`）

- **原因**: `src` が Python パスに入っていない、または仮想環境が有効化されていない。
- **対処**:
  - アプリ起動は `cd src` のうえで `python main.py`（`README.md` 通り）。
  - テストは **`sample_ec_app` ルート**で `pytest tests/` を実行する（`conftest.py` が `src` を追加する）。
  - `pip install -r requirements.txt` を実行し直す。

### `pytest` が見つからない

- **対処**: 仮想環境を有効化したうえで `pip install -r requirements.txt`。または `python -m pytest tests/` を試す。

### ポート 5000 が既に使用されている

- **原因**: 別プロセスが `127.0.0.1:5000` を使用中。
- **対処**: 該当プロセスを終了するか、`main.py` の `app.run(port=...)` を一時的に別ポートに変更する（コミットする場合はチームと調整）。

### PowerShell で `Activate.ps1` が実行できない

- **原因**: 実行ポリシーによりスクリプトがブロックされている。
- **対処**: 管理者または現在ユーザー向けに `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` などで調整する。会社ポリシーに従うこと。

### `pip install` が遅い・タイムアウトする

- **対処**: 社内プロキシやミラーの設定。`pip install -r requirements.txt -i <社内または信頼できるインデックスURL>` の利用。

### Windows で `python` が「見つからない」／Store 案内が出る

**よくある原因**

1. **`python.exe` の実体は PATH にあるが、ターミナルだけ古い**  
   VS Code / Cursor は**起動したとき**のユーザー環境変数を子プロセスに渡します。コントロールパネルや `setx` / PowerShell で `Path` を直した**あと、エディタを再起動していない**と、統合ターミナルではまだ古い `Path` のままです。
2. **`WindowsApps` のスタブが先にマッチしている**  
   `C:\Users\<ユーザー>\AppData\Local\Microsoft\WindowsApps\python.exe` は Store 用のスタブで、実行すると「インストールしてください」と出ることがあります。ユーザー `Path` では**本物の Python のフォルダを、この `WindowsApps` より前**に置く必要があります（すでにそうなっているかは次で確認）。

**まず試すこと（再起動なし）**

PowerShell で、レジストリ上の最新の `Path` をいまのターミナルに取り込み直す:

```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
python --version
```

これで動けば、**Cursor を一度すべて終了してから開き直す**と、新しいターミナルでも `python` がそのまま使えます。

**どれを指しているか確認**

```powershell
Get-Command python -All | Format-Table Source
```

`...\Python3xx\python.exe` であれば本物、`...\WindowsApps\python.exe` だけならスタブが先に来ています。

**「アプリの実行エイリアス」に `python.exe` が無い場合**

Windows のバージョンによって一覧の出方が違います。次を試してください。

- 設定の**検索ボックス**に「**実行エイリアス**」または「**app execution**」と入力し、「**アプリの実行エイリアス**」を開く。
- 一覧は**アプリ名**（例: 「Python」）でまとまっていることがあり、`python.exe` という文字列は表示されない場合があります。
- それでも見つからない場合は、**エイリアスに頼らず**上記の PATH の順序とエディタの再起動で対応して問題ありません。

**代替（インストール済みなら常に使える）**

```powershell
py --version
py -m pip install -r requirements.txt
py -m pytest tests/
```

Python Launcher（`py`）は別経路で解決されるため、PATH のスタブ問題を避けやすいです。

### テストは通るが、手動で `src` からモジュールを import できない

- **想定内**: `tests` 以外では `PYTHONPATH=src` を設定するか、`src` に `cd` してから対話セッションで試す。本番運用ではパッケージ化や `python -m` 実行に寄せると扱いやすいです。

---

## 参考リンク

- [README.md](./README.md) — 構成・起動方法・curl 例
- [PEP 8](https://peps.python.org/pep-0008/)
- [pytest ドキュメント](https://docs.pytest.org/)
- [Flask ドキュメント](https://flask.palletsprojects.com/)
