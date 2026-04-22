# プロンプト（依頼内容）

以下の要件に基づいて、CSS Selectorを生成してください。

要件：

- テーブルの3行目の「編集」ボタン
- モーダルダイアログ内の「確定」ボタン
- 動的に追加されるリストの最後の項目
- フォーム内の必須入力項目で、まだ入力されていないもの

@Day13-15/Day15/演習用/sample3.html

出力形式：各要件ごとに、CSS Selectorと説明を提示してください

---

# AI回答：`sample3.html` に基づく CSS Selector

対象HTMLは `Day13-15/Day15/演習用/sample3.html` です。説明はこのファイルのマークアップ前提です。

---

## 1. テーブルの3行目の「編集」ボタン

**CSS Selector（推奨）**

```text
[data-testid="edit-row-3"]
```

**説明**

- 3行目（データ上は `tbody` の3番目の行・鈴木一郎行）の「編集」ボタンだけに `data-testid="edit-row-3"` が付いているため、**ページ内で一意**かつ**行番号の意図**が明確です。
- クラス `btn-edit` は他行の編集ボタンにも共通のため、単独では区別できません。

**代替案**

| CSS Selector | 説明 |
|--------------|------|
| `#user-table tbody tr:nth-child(3) [data-action="edit"]` | ヘッダ行を含まない `tbody` 内で3番目の行の編集ボタン。`data-testid` が無い場合の典型的な書き方。**行の挿入・削除で番号がずれる**と別行を指す。 |
| `#user-table tbody tr[data-user-id="3"] [data-action="edit"]` | 業務キー（ユーザーID）で行を特定。**ID=3のユーザー行**という意味では安定しやすい。 |

---

## 2. モーダルダイアログ内の「確定」ボタン

**CSS Selector（推奨）**

```text
[data-testid="modal-confirm"]
```

**説明**

- モーダル内の「確定」にだけ `data-testid="modal-confirm"` が付いており、**文言（確定）やクラス変更に強い**です。

**代替案**

| CSS Selector | 説明 |
|--------------|------|
| `#modal-confirm-btn` | `id` は文書内で一意。**短くパフォーマンス的にも扱いやすい**。`id` リネーム時はセレクタ修正が必要。 |
| `#confirm-modal [data-action="confirm"]` | オーバーレイ `#confirm-modal` 配下で `data-action="confirm"` に限定。**モーダル外に同属性が増えない前提**で有効。 |
| `[data-testid="modal-dialog"] [data-action="confirm"]` | ダイアログ枠でスコープする書き方。ダイアログの `data-testid` が安定している場合に有効。 |

---

## 3. 動的に追加されるリストの最後の項目

**CSS Selector（推奨）**

```text
[data-testid="task-list"] li:last-child
```

**説明**

- タスク一覧は `ul#task-list`（`data-testid="task-list"`）の子 `li` が並ぶ構造です。**追加・削除のたびに最後の `li` が変わる**ため、`:last-child` で「常に最後の項目」を指します。
- `id` と `data-testid` の両方があるため、`#task-list li:last-child` でも同じ意味になります。

**補足（E2Eツール）**

- CSSだけで十分な場合もありますが、Playwright 等では `locator('[data-testid="task-list"] li').last()` のように **APIで「最後」** を取る方法もよく使われます（動的リストと相性が良い）。

**注意**

- サンプルでは最後の `li` に `task-item-last` クラスが付いていますが、**動的追加のたびにクラスを更新し続ける実装とは限らない**ため、運用では `:last-child` や「最後の要素」APIの方が安全なことが多いです。

---

## 4. フォーム内の必須入力項目で、まだ入力されていないもの

**CSS Selector（HTML5制約バリデーションを利用する場合）**

```text
#registration-form input[required]:invalid
```

**説明**

- `sample3.html` の登録フォームでは、氏名・メール・電話が `required` です。**値が空で制約を満たさない** `input` は `:invalid` になりやすく、未入力の必須欄をまとめて拾えます（このサンプルでは氏名に値があり、メール・電話は空のため、該当しうるのは主にメールと電話）。
- **注意**: `:invalid` は「未入力」だけでなく、**形式エラー**（例: メールアドレスの形式が不正）でも真になることがあります。**「空だけ」をCSSだけで厳密に区別するのは難しい**場合があります。

**よりフォームに紐づける書き方**

```text
form[data-testid="registration-form"] input[required]:invalid
```

**代替・補足**

| 方法 | 説明 |
|------|------|
| `input[required]:placeholder-shown` | **プレースホルダが表示されている＝未入力**のときにマッチ（`placeholder` がある欄向け）。電話のように `placeholder` が無い欄はマッチしない。 |
| XPath やテストコードでの判定 | 「必須かつ値が空」だけを厳密に見たい場合は、**ブラウザAPI（`checkValidity` / `value` の長さ）**や **XPath** を検討する。 |
| セレクタで「複数要素」 | `:invalid` が複数ヒットしうるため、アサーションでは **件数** や **各要素の確認** が必要。 |

---

## 参考：本サンプルでの対応関係（確認用）

| 要件 | マークアップ上の目印（例） |
|------|---------------------------|
| 3行目の編集 | `tbody` 3行目のボタンに `data-testid="edit-row-3"` |
| 確定 | `#modal-confirm-btn` / `data-testid="modal-confirm"` |
| リスト最後 | `#task-list` の `li:last-child` |
| 必須未入力 | `#registration-form` 内の `input[required]` のうち、空または不正で `:invalid` になるもの |
