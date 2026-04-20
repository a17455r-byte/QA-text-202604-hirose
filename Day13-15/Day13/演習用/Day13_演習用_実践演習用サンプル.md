# 実践演習用サンプル（セクション4用）

本ドキュメントは、Day 13「Web基礎技術　HTML/CSSと開発者ツール」の**セクション4「実践：HTML/CSSの解析と開発者ツールの活用」**で使用するデータです。ここで用意したサンプルで実践演習を行います。

## 使い方

- **ステップ1（HTML構造の分析）**: 下の「実践演習用HTML（コピー用）」をプロンプトに貼り付けてAIに分析させてください。
- **ステップ2（CSSの分析）**: 下の「実践演習用CSS（コピー用）」をプロンプトに貼り付けてAIに分析させてください。
- **ステップ3・4（開発者ツールでの確認）**: **Day13_演習用_実践演習用ページ.html** をブラウザで開き、Elementsタブ・Networkタブの操作対象として使用してください（ファイルをダブルクリックするか、ブラウザの「ファイルを開く」で開けます）。

---

## 実践演習用HTML（コピー用）

ステップ1のプロンプト例の「[HTMLコードを貼り付け、またはURLを指定]」の位置に、以下を貼り付けてください。

```html
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>お問い合わせ - 実践演習用サンプル</title>
    <link rel="stylesheet" href="practice.css">
</head>
<body>
    <header class="page-header">
        <h1>お問い合わせ</h1>
    </header>
    <main class="container" id="main-content">
        <p>以下のフォームからお問い合わせください。</p>
        <form id="contact-form" action="#" method="post">
            <div class="form-group">
                <label for="name">お名前</label>
                <input type="text" id="name" name="name" required>
            </div>
            <div class="form-group">
                <label for="email">メールアドレス</label>
                <input type="email" id="email" name="email" required>
            </div>
            <div class="form-group">
                <label for="message">お問い合わせ内容</label>
                <textarea id="message" name="message" required></textarea>
            </div>
            <button type="submit" class="btn-submit">送信する</button>
        </form>
    </main>
    <footer class="page-footer">
        <p>&copy; 2025 実践演習用サンプル</p>
    </footer>
</body>
</html>
```

---

## 実践演習用CSS（コピー用）

ステップ2のプロンプト例の「[CSSコードを貼り付け]」の位置に、以下を貼り付けてください。

```css
* { box-sizing: border-box; }

body {
    font-family: "Helvetica Neue", Arial, "Hiragino Sans", sans-serif;
    font-size: 16px;
    line-height: 1.6;
    color: #333;
    margin: 0;
    padding: 0;
    background-color: #f5f5f5;
}

.page-header {
    background-color: #1a5276;
    color: #fff;
    padding: 1rem 2rem;
}

.page-header h1 { margin: 0; font-size: 1.5rem; }

.container {
    max-width: 600px;
    margin: 2rem auto;
    padding: 2rem;
    background-color: #fff;
    border-radius: 8px;
    box-shadow: 0 1px 3px rgba(0,0,0,0.1);
}

.form-group {
    margin-bottom: 1.25rem;
}

.form-group label {
    display: block;
    font-weight: 600;
    margin-bottom: 0.25rem;
}

.form-group input,
.form-group textarea {
    width: 100%;
    padding: 0.5rem;
    border: 1px solid #bdc3c7;
    border-radius: 4px;
    font-size: 1rem;
}

.form-group textarea { min-height: 120px; resize: vertical; }

.btn-submit {
    padding: 0.75rem 1.5rem;
    background-color: #1a5276;
    color: #fff;
    border: none;
    border-radius: 4px;
    font-size: 1rem;
    cursor: pointer;
}

.btn-submit:hover { background-color: #154360; }

.page-footer {
    margin-top: 2rem;
    padding: 1rem 2rem;
    text-align: center;
    font-size: 0.875rem;
    color: #7f8c8d;
}

@media (max-width: 640px) {
    .container { margin: 1rem; padding: 1rem; }
}
```

---

**想定用途**: Day 13 セクション4「実践」全体（ステップ1〜4）。本サンプルと「Day13_演習用_実践演習用ページ.html」で実践演習を完結できます。
