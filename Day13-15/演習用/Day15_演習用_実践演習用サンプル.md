# 実践演習用サンプル（セクション4用）- Day15

本ドキュメントは、Day 15「Web基礎技術　CSS Selector・Webページ分析・復習と補足」の**セクション4「実践：Webページ分析とCSS Selectorの特定」**で使用するデータです。ここで用意したサンプルのみで実践演習を行います。

## 使い方

- **ステップ1（HTML構造の確認）**: **Day15_演習用_実践演習用ページ.html** をブラウザで開き、開発者ツールのElementsタブでHTML構造・属性を確認してください。
- **ステップ2（要素の特定方法の検討）**: 下の「実践演習用HTML（コピー用）」をプロンプト例で使用し、AIにCSS Selectorを生成させてください。
- **ステップ3（開発者ツールでの検証）**: 同じく **Day15_演習用_実践演習用ページ.html** を開いた状態で、開発者ツールのConsoleにテキストのコード例を入力してセレクタを検証してください。

---

## 実践演習用HTML（コピー用）

ステップ2のプロンプト例で使用するHTMLです。「（Day15_演習用_実践演習用サンプル.md のHTMLコードを使用）」の位置に、以下を貼り付けてください。

```html
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商品一覧 - Day15 実践演習用</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: sans-serif; margin: 0; padding: 0; background: #f5f5f5; }
        .header { background: #2c3e50; color: #fff; padding: 1rem 2rem; display: flex; align-items: center; gap: 1.5rem; }
        .header h1 { margin: 0; font-size: 1.25rem; }
        .search-box { flex: 1; max-width: 400px; padding: 0.5rem; border: 1px solid #bdc3c7; border-radius: 4px; }
        .cart-icon { width: 32px; height: 32px; background: #3498db; border-radius: 4px; display: flex; align-items: center; justify-content: center; color: #fff; text-decoration: none; font-size: 0.875rem; }
        #login-button { padding: 0.5rem 1rem; background: #e74c3c; color: #fff; border: none; border-radius: 4px; cursor: pointer; }
        main { max-width: 900px; margin: 2rem auto; padding: 0 1rem; }
        .product-list { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 1rem; list-style: none; padding: 0; margin: 0; }
        .product-card { background: #fff; border: 1px solid #ddd; border-radius: 8px; padding: 1rem; }
        .product-title { font-weight: bold; margin: 0 0 0.5rem 0; }
        .product-price { color: #27ae60; }
        .pagination { margin-top: 2rem; display: flex; justify-content: center; gap: 0.5rem; }
        .pagination a, .pagination span { padding: 0.5rem 1rem; border: 1px solid #bdc3c7; border-radius: 4px; text-decoration: none; color: #333; }
        .pagination .next { background: #3498db; color: #fff; border-color: #3498db; }
    </style>
</head>
<body>
    <header class="header">
        <h1>Day15 実践演習用 - 商品一覧</h1>
        <input type="search" id="product-search" class="search-box" placeholder="商品を検索" aria-label="商品検索" data-testid="product-search">
        <a href="#" class="cart-icon" id="cart-icon" aria-label="カート" data-testid="cart-icon">カート</a>
        <button type="button" id="login-button" class="btn-login" data-testid="login-button">ログイン</button>
    </header>
    <main>
        <ul class="product-list" id="product-list" data-testid="product-list">
            <li class="product-card" data-product-id="1">
                <p class="product-title">商品A</p>
                <p class="product-price">1,000円</p>
            </li>
            <li class="product-card" data-product-id="2">
                <p class="product-title">商品B</p>
                <p class="product-price">2,000円</p>
            </li>
            <li class="product-card" data-product-id="3">
                <p class="product-title">商品C</p>
                <p class="product-price">1,500円</p>
            </li>
        </ul>
        <nav class="pagination" aria-label="ページネーション" data-testid="pagination">
            <span aria-current="page">1</span>
            <a href="#" class="next" data-testid="pagination-next">次へ</a>
        </nav>
    </main>
</body>
</html>
```

---

**想定用途**: Day 15 セクション4「実践：Webページ分析とCSS Selectorの特定」全体。本サンプルと「Day15_演習用_実践演習用ページ.html」で実践演習を完結できます。
