# `sample_ec_app` — `src/auth.py` の pytest テスト

対象コード: `Day05/sample_ec_app/src/auth.py`  
テストファイル: `Day05/sample_ec_app/tests/test_auth.py`

## テスト一覧（9件）

| テスト関数名 | 内容 |
|--------------|------|
| `test_register_success` | 正常登録と完了メッセージ |
| `test_register_duplicate` | 同名の二重登録を拒否 |
| `test_register_empty_fields` | ユーザー名／パスワード／両方が空 |
| `test_login_success` | 登録後の正しいパスワードで成功 |
| `test_login_wrong_password` | 誤ったパスワードで拒否 |
| `test_login_unknown_user` | 未登録ユーザーで拒否 |
| `test_get_user_found` | 登録済みユーザーの取得 |
| `test_get_user_not_found` | 未登録は `None` |
| `test_password_stored_plaintext_learning_example` | 教材用・平文保存の確認 |

## 補足

- 各テストの前後で `auth.reset_store()` を実行する **autouse fixture**（`_clean_auth`）により、モジュール内の `_users` がテスト同士で混ざらないようにしている。

## 実行例

プロジェクトルートを `sample_ec_app` にして次を実行する。

```bash
py -m pytest tests/test_auth.py -v
```

（環境により `python -m pytest` でも可。）

確認済み: 上記コマンドで **9 passed**。
