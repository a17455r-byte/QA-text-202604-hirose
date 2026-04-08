# simple_app — 簡単な計算アプリ

四則演算を行う小さな Python サンプルです。`main.py` に計算ロジックとエントリポイント、`utils.py` に数値の検証や文字列操作などの補助関数を置いています。

## 構成

| ファイル / ディレクトリ | 説明 |
|------------------------|------|
| `main.py` | メイン処理・計算関数 |
| `utils.py` | 数値検証・文字列操作などのユーティリティ |
| `tests/test_main.py` | `main` の `pytest` テスト |
| `tests/test_utils.py` | `utils` の `pytest` テスト |

## utils の文字列系機能

`utils.py` には次のような文字列用ヘルパーがあります（引数はすべて `str`。それ以外は `TypeError`）。

| 関数 | 説明 |
|------|------|
| `ensure_str(value, name=...)` | `str` でなければ例外を出し、文字列をそのまま返す |
| `to_uppercase(text)` | すべて大文字に変換（`str.upper`） |
| `to_lowercase(text)` | すべて小文字に変換（`str.lower`） |
| `reverse_string(text)` | 文字の並びを逆にする（スライス `[::-1]`） |

## 前提

- Python 3 系
- テスト実行時は `pytest` がインストールされていること

## 使い方（参考）

アプリを起動する例（ローカルで実行する場合）:

```bash
python main.py
```

テストを実行する例:

```bash
pytest tests/
```
