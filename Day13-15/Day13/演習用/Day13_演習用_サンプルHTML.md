# サンプルECサイト 商品詳細ページ HTML（演習用サンプル）

本ドキュメントは、Day 13「Web基礎技術　HTML/CSSと開発者ツール」演習1「HTML構造の分析」用のサンプルHTMLです。以下のHTMLコードをコピーして、Day13のプロンプト例の「HTMLコードを貼り付け」の位置に貼り付けて実行してください。

---

## 演習用サンプルHTML（コピー用）

```html
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商品詳細 - サンプルECサイト</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <header class="site-header" id="main-header">
        <nav aria-label="メインメニュー">
            <ul class="nav-list">
                <li><a href="/">ホーム</a></li>
                <li><a href="/products">商品一覧</a></li>
                <li><a href="/cart">カート</a></li>
            </ul>
        </nav>
    </header>

    <main id="content" role="main">
        <article class="product-detail" data-product-id="P001">
            <h1>サンプル商品A</h1>
            <section class="product-info">
                <h2>商品説明</h2>
                <p>この商品は演習用のサンプルです。HTML構造の分析にご利用ください。</p>
                <ul>
                    <li>特徴1: 分析観点が網羅されている</li>
                    <li>特徴2: フォーム要素を含む</li>
                    <li>特徴3: セマンティック要素を使用</li>
                </ul>
            </section>

            <section class="product-form">
                <h2>購入オプション</h2>
                <form id="purchase-form" action="/cart/add" method="post">
                    <label for="quantity">数量</label>
                    <input type="number" id="quantity" name="quantity" min="1" max="99" value="1" required>
                    <label for="size">サイズ</label>
                    <select id="size" name="size">
                        <option value="S">S</option>
                        <option value="M" selected>M</option>
                        <option value="L">L</option>
                    </select>
                    <button type="submit" class="btn-primary">カートに追加</button>
                </form>
            </section>
        </article>
    </main>

    <footer class="site-footer">
        <p>&copy; 2025 サンプルECサイト</p>
    </footer>
</body>
</html>
```

---

**想定用途**: Day 13 演習1「HTML構造の分析」用。基本構造・主要要素・階層・属性・セマンティックHTML・テスト設計への示唆の各観点で分析するためのサンプルです。
