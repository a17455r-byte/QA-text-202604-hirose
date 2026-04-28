# 画面遷移図「1. 個人ユーザー：認証まわり」 とモック `templates` の整合性

**比較対象**

- 遷移図: `Day16-19/Day18/図_BtoBtoC/Day18_BtoBtoC_画面遷移図.md` セクション「1. 個人ユーザー：認証まわり」
- モック: `Day16-19/演習用/Day18-BtoBtoCサイト仕様/モック（参考までに）/templates`（同回答時点のファイル構成を前提）

**結論（要約）**  
ログイン・新規登録・未ログイン時のヘッダ導線・ログイン画面からのパスワード忘れ/新規登録リンクは **モックと遷移図の想定に整合**しています。一方、**パスワード再設定の申請画面・実行画面**は **画面設計 `04_画面設計.md` には存在するURLだが、当該モック `templates` 内にHTMLが存在しない**ため、遷移図の 2 段階（`/password/reset` → `/password/reset/confirm`）は **モック上は未表現**です。

---

## 1. 一致している点

| 遷移図の想定 | モックの根拠 |
|--------------|--------------|
| モールTOP（`/`）からログイン・新規登録へ | `layout/base.html` で、未ログイン時に `th:href="@{/login}"` および `th:href="@{/register}"`。`index.html` も同ヘッダー利用。 |
| ログイン画面 `/login` | `user/login.html` があり、フォームは `th:action="@{/login}"`（POST）。 |
| 新規登録画面 `/register` | `user/register.html` があり、フォームは `th:action="@{/register}"`（POST）。 |
| ログイン画面から「パスワードを忘れた方」 | `user/login.html` 内: `th:href="@{/password/reset}"` |
| ログイン画面から「新規登録」 | 同: `th:href="@{/register}"` |

上記の **URL パス**は `docs/04_画面設計.md` の定義と、モックの **th:href** が揃っています。

---

## 2. 不足・未確認（モック側）

| 遷移図の想定 | モック |
|--------------|--------|
| `/password/reset`（リセット**申請**） | ログイン画面に**リンクはある**が、申請画面用の **HTML テンプレートは `templates` 配下に存在しなかった**（`user/login.html` のパス先のみ）。 |
| `/password/reset/confirm?token=…`（リセット**実行**） | **対応するHTMLなし** → 遷移図の「PR1 → PR2」および「PR2 完了 → ログイン」は、**当モック範囲では画面として確認できない**。 |
| 登録完了後の遷移先 | 図は「登録完了 → モールTOP」想定。`register.html` には戻るリンク等はなく、**実遷移はバックエンド（リダイレクト）依存**（静的モックのみでは保証不能）。 |

---

## 3. 解釈・補足

- **図の「L → 成功 → T（モールTOP）」**  
  ログイン成功後の遷移は、テンプレート上はリダイレクト仕様のため、**本モックのHTML単体では検証不能**。設計上は妥当な想定として扱う。
- **店舗向け** `store/login.html` は、個別に `th:href="@{/store/password/reset}"` 等の記載があり、**個人ユーザー**の `/password/reset` とは**別導線**。今回の「1. 個人ユーザー：認証まわり」以外の線として混同に注意。

---

## 4. 参照ファイル（モック例）

- `templates/layout/base.html` … 未ログイン: `/login`, `/register`
- `templates/user/login.html` … ログインフォーム、 `/password/reset`, `/register`
- `templates/user/register.html` … 新規登録フォーム
- `templates/index.html` … トップ（ヘッダーに同 base）

---

*本メモは、上記2パスに対する整合性確認の回答内容を、Day18 フォルダ用に文書化したものです。*
