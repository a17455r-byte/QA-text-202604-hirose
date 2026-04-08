# サンプルECサイト 商品詳細ページ CSS（演習用サンプル）

本ドキュメントは、Day 13「Web基礎技術　HTML/CSSと開発者ツール」演習2「CSSの分析」用のサンプルCSSです。Day13_演習用_サンプルHTML.md の商品詳細ページに対応するスタイルです。以下のCSSコードをコピーして、Day13のプロンプト例の「CSSコードを貼り付け」の位置に貼り付けて実行してください。

---

## 演習用サンプルCSS（コピー用）

```css
/* リセット・基本 */
* {
    box-sizing: border-box;
}

body {
    font-family: "Helvetica Neue", Arial, "Hiragino Kaku Gothic ProN", sans-serif;
    font-size: 16px;
    line-height: 1.6;
    color: #333;
    margin: 0;
    padding: 0;
}

/* ヘッダー（Flexboxレイアウト） */
.site-header {
    position: sticky;
    top: 0;
    background-color: #2c3e50;
    color: #ecf0f1;
    padding: 1rem 2rem;
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.site-header .nav-list {
    display: flex;
    list-style: none;
    margin: 0;
    padding: 0;
    gap: 1.5rem;
}

.site-header a {
    color: #ecf0f1;
    text-decoration: none;
}

.site-header a:hover,
.site-header a:focus {
    color: #3498db;
    text-decoration: underline;
}

/* メインコンテンツ */
#content {
    max-width: 800px;
    margin: 0 auto;
    padding: 2rem;
}

.product-detail {
    background-color: #fff;
    border: 1px solid #ddd;
    border-radius: 8px;
    padding: 2rem;
}

.product-detail h1 {
    font-size: 1.75rem;
    margin-top: 0;
    border-bottom: 2px solid #3498db;
    padding-bottom: 0.5rem;
}

.product-info,
.product-form {
    margin-top: 1.5rem;
}

.product-form form {
    display: grid;
    grid-template-columns: auto 1fr;
    gap: 0.75rem 1rem;
    align-items: center;
    max-width: 400px;
}

.product-form label {
    font-weight: 600;
}

.product-form input[type="number"],
.product-form select {
    padding: 0.5rem;
    border: 1px solid #bdc3c7;
    border-radius: 4px;
    font-size: 1rem;
}

.btn-primary {
    grid-column: span 2;
    padding: 0.75rem 1.5rem;
    background-color: #3498db;
    color: #fff;
    border: none;
    border-radius: 4px;
    font-size: 1rem;
    cursor: pointer;
}

.btn-primary:hover {
    background-color: #2980b9;
}

.btn-primary:focus {
    outline: 2px solid #3498db;
    outline-offset: 2px;
}

/* フッター */
.site-footer {
    margin-top: 3rem;
    padding: 1rem 2rem;
    background-color: #ecf0f1;
    text-align: center;
    font-size: 0.875rem;
    color: #7f8c8d;
}

/* レスポンシブ（メディアクエリ） */
@media (max-width: 768px) {
    .site-header {
        padding: 0.75rem 1rem;
    }

    .site-header .nav-list {
        flex-direction: column;
        gap: 0.5rem;
    }

    #content {
        padding: 1rem;
    }

    .product-detail {
        padding: 1rem;
    }

    .product-form form {
        grid-template-columns: 1fr;
    }

    .btn-primary {
        grid-column: 1;
    }
}

@media (max-width: 480px) {
    body {
        font-size: 14px;
    }

    .product-detail h1 {
        font-size: 1.5rem;
    }
}
```

---

**想定用途**: Day 13 演習2「CSSの分析」用。セレクタの種類・主要プロパティ・レイアウト（flex・grid・position）・メディアクエリ・テスト設計への示唆の各観点で分析するためのサンプルです。Day13_演習用_サンプルHTML.md と同一ページのスタイルです。
