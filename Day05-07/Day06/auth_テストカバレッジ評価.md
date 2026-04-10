# `auth.py` と `test_auth.py` — テストカバレッジの評価

対象:

- `Day05/sample_ec_app/src/auth.py`
- `Day05/sample_ec_app/tests/test_auth.py`

※ 評価時点では `pytest-cov` は未導入のため行カバレッジの数値は付けていない。分岐・公開 API とテストの対応で判断している。

---

## 結論

このモジュールの規模と目的（学習用の最小実装）に対して、**テストは十分に近い**。

`register` / `login` の主要な分岐は一通り押さえられ、`get_user` の成功・失敗もある。教材としての「平文保存」の確認も入っている。

一方で、**厳密な仕様の網羅や探索的テスト**まで求めるなら、後述のギャップを足す余地がある。

---

## 関数・分岐とテストの対応

| 対象 | 内容 | テストでの扱い |
|------|------|----------------|
| `register` | 必須チェック（空ユーザー名／空パスワード／両方） | `test_register_empty_fields` で 3 パターン |
| `register` | 重複ユーザー名 | `test_register_duplicate` |
| `register` | 成功パス（辞書への格納） | `test_register_success` ほか |
| `login` | ユーザー不在 | `test_login_unknown_user` |
| `login` | パスワード不一致 | `test_login_wrong_password` |
| `login` | 成功 | `test_login_success` |
| `get_user` | ヒット／ミス | `test_get_user_found` / `test_get_user_not_found` |
| 平文保存 | `get_user` 経由でパスワードがそのまま | `test_password_stored_plaintext_learning_example` |
| `reset_store` | `_users.clear()` | **直接のアサートなし**（fixture で毎回実行されるため、間接的には動いている） |

`register` / `login` の到達可能な return は、実質すべてどれかのテストで通っている（成功・重複・必須エラー・不在・不一致・ログイン成功）。

---

## 足りない／弱いと言える点（優先度付き）

1. **`reset_store` の単体テスト（低〜中）**  
   「登録 → `reset_store()` → `get_user` が `None`」のような 1 本があると、テスト用 API の契約が文書化され、リグレッションも拾いやすい。

2. **`login` の空パスワード（低）**  
   登録済みユーザーに対して `login("bob", "")` は「不一致」分岐。`test_login_wrong_password` と同じ分岐なので行カバレッジ上は冗長だが、`auth_認証機能_テストケース.md` の AUTH-A-003 のように仕様メモと pytest を揃えたい場合は追加の価値がある。

3. **空白のみのユーザー名・パスワード（低）**  
   Python では `not " "` は偽なので、`" "` は「必須エラー」にならず登録可能。**バグか仕様か決めていない挙動**なので、意図を固定するならテストで明示するか、仕様としてドキュメント化する余地がある。

4. **探索的・セキュリティ系（要件次第）**  
   長大パスワード、記号だらけのユーザー名などは `auth_認証機能_テストケース.md` にあるが `test_auth.py` には無い。`auth.py` が辞書ベースで SQL を使わない限り、単体テストの「十分さ」は目的による（API 全体の E2E で別途やる割り切りもありえる）。

---

## まとめ

- **分岐カバレッジの観点**: このファイル単体ではおおむね十分。
- **テストヘルパー `reset_store` の明示的検証**: あるとより堅い。
- **より厚いテストスイート**: Day06 の手動ケース表にある項目を pytest に落とすかは、カリキュラムのゴール次第。

`pytest-cov` を入れて次を実行すると、行単位の 100% 近傍も数値で確認できる。

```bash
py -m pytest tests/test_auth.py --cov=auth --cov-report=term-missing
```

（環境により `python -m pytest` でも可。`sample_ec_app` をカレントにして実行する。）
