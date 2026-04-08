# 複雑な要素を含むHTML（演習用サンプル）- Day15 演習3

本ドキュメントは、Day 15「Web基礎技術　CSS Selector・Webページ分析・復習と補足」セクション3 **演習3「複雑な要素の特定」**用のサンプルHTMLです。以下のHTMLコードをコピーして、演習3のプロンプト例で使用してください。

---

## 演習用サンプルHTML（コピー用）

```html
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>複雑な要素の特定 - 演習3用サンプル</title>
    <style>
        .modal-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,0.5); }
        .modal-overlay.is-open { display: flex; align-items: center; justify-content: center; }
        .modal-dialog { background: #fff; padding: 1.5rem; border-radius: 8px; min-width: 320px; }
        .modal-dialog .btn { margin-left: 0.5rem; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #ccc; padding: 0.5rem 1rem; text-align: left; }
        .item-list { list-style: none; padding: 0; margin: 0; }
        .item-list li { padding: 0.5rem; border-bottom: 1px solid #eee; }
        .form-group { margin-bottom: 1rem; }
        .form-group label { display: block; margin-bottom: 0.25rem; }
        .required::after { content: " *"; color: #c00; }
    </style>
</head>
<body>
    <main class="content-page">
        <h1>複雑な要素の特定（演習3用）</h1>

        <!-- 1. テーブル：3行目に「編集」ボタン -->
        <section class="table-section" data-testid="user-table-section">
            <h2>ユーザー一覧</h2>
            <table class="data-table" id="user-table" data-testid="user-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>名前</th>
                        <th>操作</th>
                    </tr>
                </thead>
                <tbody>
                    <tr class="user-row" data-user-id="1">
                        <td>1</td>
                        <td>山田太郎</td>
                        <td><button type="button" class="btn btn-edit" data-action="edit">編集</button></td>
                    </tr>
                    <tr class="user-row" data-user-id="2">
                        <td>2</td>
                        <td>佐藤花子</td>
                        <td><button type="button" class="btn btn-edit" data-action="edit">編集</button></td>
                    </tr>
                    <tr class="user-row" data-user-id="3">
                        <td>3</td>
                        <td>鈴木一郎</td>
                        <td><button type="button" class="btn btn-edit" data-action="edit" data-testid="edit-row-3">編集</button></td>
                    </tr>
                    <tr class="user-row" data-user-id="4">
                        <td>4</td>
                        <td>田中美咲</td>
                        <td><button type="button" class="btn btn-edit" data-action="edit">編集</button></td>
                    </tr>
                </tbody>
            </table>
        </section>

        <!-- 2. モーダルダイアログ：「確定」ボタン -->
        <div id="confirm-modal" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="modal-title">
            <div class="modal-dialog" data-testid="modal-dialog">
                <h2 id="modal-title">確認</h2>
                <p>この内容で送信しますか？</p>
                <div class="modal-actions">
                    <button type="button" class="btn btn-cancel" data-action="cancel">キャンセル</button>
                    <button type="button" class="btn btn-primary btn-confirm" id="modal-confirm-btn" data-action="confirm" data-testid="modal-confirm">確定</button>
                </div>
            </div>
        </div>

        <!-- 3. 動的に追加されるリスト（最後の項目を特定する想定） -->
        <section class="list-section" data-testid="dynamic-list-section">
            <h2>タスク一覧</h2>
            <ul class="item-list" id="task-list" data-testid="task-list">
                <li class="task-item" data-task-id="1">タスクA</li>
                <li class="task-item" data-task-id="2">タスクB</li>
                <li class="task-item" data-task-id="3">タスクC</li>
                <li class="task-item task-item-last" data-task-id="4">タスクD（最後に追加された項目）</li>
            </ul>
            <button type="button" class="btn btn-add" id="add-task-btn" data-testid="add-task">項目を追加</button>
        </section>

        <!-- 4. フォーム：必須入力項目（入力済みと未入力が混在） -->
        <section class="form-section" data-testid="registration-form-section">
            <h2>登録フォーム</h2>
            <form id="registration-form" class="registration-form" data-testid="registration-form">
                <div class="form-group">
                    <label for="name" class="required">氏名</label>
                    <input type="text" id="name" name="name" class="form-control" required value="山田太郎">
                </div>
                <div class="form-group">
                    <label for="email" class="required">メールアドレス</label>
                    <input type="email" id="email" name="email" class="form-control" required placeholder="未入力">
                </div>
                <div class="form-group">
                    <label for="phone" class="required">電話番号</label>
                    <input type="tel" id="phone" name="phone" class="form-control" required>
                </div>
                <div class="form-group">
                    <label for="memo">備考（任意）</label>
                    <input type="text" id="memo" name="memo" class="form-control">
                </div>
                <button type="submit" class="btn btn-primary" data-testid="submit-form">送信</button>
            </form>
        </section>
    </main>
</body>
</html>
```

---

## 演習3で特定する要素の対応

| 要件 | 対応する要素のヒント |
|------|----------------------|
| テーブルの3行目の「編集」ボタン | `#user-table` の `tbody` 内、3行目（3番目の `tr`）の「編集」ボタン |
| モーダルダイアログ内の「確定」ボタン | `.modal-dialog` 内の「確定」ボタン（`#modal-confirm-btn` や `[data-action="confirm"]`） |
| 動的に追加されるリストの最後の項目 | `#task-list` の最後の `.task-item`（`:last-child` など） |
| フォーム内の必須入力項目で、まだ入力されていないもの | `#registration-form` 内の `required` 付き `input` のうち、value が空のもの（※未入力の判定はCSSのみでは難しいため、`:invalid` や属性の組み合わせなど、候補の議論が想定されます） |

**想定用途**: Day 15 演習3「複雑な要素の特定」用。テーブル・モーダル・リスト・フォームを含むHTMLです。各要件に対応するCSS Selectorを、AIに生成・説明させるためのサンプルとして使用します。
