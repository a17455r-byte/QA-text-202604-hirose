# ログインフォーム HTML（演習用サンプル）- Day15

本ドキュメントは、Day 15「Web基礎技術　CSS Selector・Webページ分析・復習と補足」セクション3 演習1「CSS Selectorの生成」用のサンプルHTMLです。以下のHTMLコードをコピーして、Day15のプロンプト例の「[HTMLコードを貼り付け]」の位置に貼り付けて実行してください。

---

## 演習用サンプルHTML（コピー用）

```html
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ログイン - 演習用サンプル</title>
</head>
<body>
    <main class="login-page">
        <h1>ログイン</h1>
        <form id="login-form" class="auth-form" action="/login" method="post" data-testid="login-form">
            <div class="form-group">
                <label for="email">メールアドレス</label>
                <input type="email" id="email" name="email" class="form-control" placeholder="example@example.com" data-testid="email-input" required>
            </div>
            <div class="form-group">
                <label for="password">パスワード</label>
                <input type="password" id="password" name="password" class="form-control" data-testid="password-input" required>
            </div>
            <div id="error-message" class="error-area" role="alert" aria-live="polite" data-testid="error-message">
                <!-- エラー時のみメッセージを表示 -->
            </div>
            <button type="submit" id="login-button" class="btn btn-primary" data-testid="login-button">ログイン</button>
        </form>
    </main>
</body>
</html>
```

---

**想定用途**: Day 15 演習1「CSS Selectorの生成」用。ログインボタン・メールアドレス入力欄・パスワード入力欄・エラーメッセージ表示エリアを特定するセレクタを、AIに生成させるためのサンプルです。id、class、data-testid などが含まれており、複数の候補を比較する演習に適しています。
