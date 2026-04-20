あなたは経験豊富なQAエンジニアです。  
以下のHTMLコードの構造を分析してください。

**分析観点：**  
1. HTMLの基本構造（DOCTYPE、html、head、body）  
2. 主要な要素（見出し、段落、リスト、リンク、画像、フォームなど）  
3. 要素の階層構造（親子関係、ネスト）  
4. 属性（id、class、data属性など）  
5. セマンティックHTML（意味のある要素の使用）  
6. テスト設計への示唆（要素の特定方法、テスト観点）  

**出力形式：** Markdown形式で、各観点ごとに見出しと箇条書きを使用してください  
専門用語は最後に表形式で解説してください  

---

## 対象コード（参照）

`Day13_演習用_サンプルHTML.md` 内のサンプル商品詳細ページ（`<!DOCTYPE html>` 〜 `</html>`）。

---

## 1. HTMLの基本構造（DOCTYPE、html、head、body）

- **DOCTYPE**: `<!DOCTYPE html>` により HTML5 文書として宣言されている。
- **html**: `lang="ja"` で文書言語が日本語と明示されている（スクリーンリーダーや検索エンジン向け）。
- **head**: 文字コード（UTF-8）、ビューポート、ページタイトル、外部スタイルシートの参照が含まれる。
- **body**: ヘッダー（`header`）、メイン（`main`）、フッター（`footer`）の3ブロックで大枠が区切られている。

## 2. 主要な要素

- **見出し**: `h1`（商品名）、`h2`（「商品説明」「購入オプション」）。
- **段落**: `p` が商品説明文とフッターの著作権表記に使用されている。
- **リスト**: `ul` / `li` で特徴の列挙。
- **リンク**: `nav` 内に `a` が3つ（ホーム、商品一覧、カート）。いずれも相対パス風の URL。
- **画像**: 本サンプルには **画像要素（`img`）は含まれていない**。
- **フォーム**: `form` に `label`、`input[type="number"]`、`select`、`option`、`button[type="submit"]` が含まれる。

## 3. 要素の階層構造（親子・ネスト）

- `html`  
  - `head` … `meta`, `title`, `link`  
  - `body`  
    - `header.site-header`  
      - `nav`  
        - `ul.nav-list`  
          - `li` ×3 … 各 `a`  
    - `main#content`  
      - `article.product-detail`  
        - `h1`  
        - `section.product-info` … `h2`, `p`, `ul`（`li`×3）  
        - `section.product-form` … `h2`, `form#purchase-form`  
          - `label` + `input#quantity`  
          - `label` + `select#size`（`option`×3）  
          - `button.btn-primary`  
    - `footer.site-footer` … `p`  

ネストは「サイト共通ナビ → 記事単位の詳細 → 説明セクションと購入フォームセクション」という整理された階層になっている。

## 4. 属性（id、class、data属性など）

- **id**: `main-header`, `content`, `purchase-form`, `quantity`, `size` — ページ内で一意を意図した識別子（重複がない前提）。
- **class**: `site-header`, `nav-list`, `product-detail`, `product-info`, `product-form`, `btn-primary`, `site-footer` — レイアウト・見た目用のグルーピング。
- **data属性**: `article` に `data-product-id="P001"` — 商品IDを DOM に保持（スクリプトやテストで商品を特定しやすい）。
- **その他**: `form` の `action="/cart/add"`、`method="post"`；`input` の `min`/`max`/`value`/`required`；`select` の `selected` 付きオプション（M が初期選択）。

## 5. セマンティックHTML

- **明示的なランドマーク**: `header`, `nav`, `main`, `article`, `section`, `footer` が使われ、ページの役割が区切られている。
- **補助**: `nav` に `aria-label="メインメニュー"`、`main` に `role="main"`（`main` は本来暗黙のロールを持つが、明示的に補強している）。
- **見出し階層**: `article` 直下に `h1`、その下のセクションに `h2` と、大見出し→中見出しの順序が取れている。

## 6. テスト設計への示唆（特定方法・テスト観点）

- **安定したセレクタ**: `id`（`purchase-form`, `quantity`, `size`）や `data-product-id` は E2E での要素特定に向く。`class` は CSS 変更で変わりやすいため、優先度は id / data / ロール・ラベル関連が高め。
- **フォーム系テスト**: 数量の `min`/`max`（1〜99）、必須（`required`）、初期値（数量1・サイズM）、POST 先 `/cart/add` の送信仕様の確認。
- **ナビゲーション**: 3リンクの遷移先（`/`, `/products`, `/cart`）の期待レスポンスや SPA ならルーティングの確認。
- **アクセシビリティ観点**: `label` と `for` の対応、`nav` の `aria-label`、見出し順序、言語 `lang` の妥当性。
- **回帰の観点**: `data-product-id` や `article` の構造が変わると、商品単位の自動化が壊れやすいため変更影響のチェックポイントになりうる。

---

## 専門用語の解説

| 用語 | 解説 |
|------|------|
| DOCTYPE | ブラウザに「どの HTML の文法で解釈するか」を伝える宣言。HTML5 では `<!DOCTYPE html>` が標準。 |
| `lang` 属性 | 文書や要素の言語を BCP 47 形式で指定する属性。支援技術やフォント選択などに利用される。 |
| `meta charset` | 文字エンコーディング（ここでは UTF-8）を指定し、文字化けを防ぐ。 |
| `viewport` | モバイル表示時の表示領域のスケールを制御する meta。レスポンシブ対応でよく使う。 |
| セマンティック HTML | 見た目だけでなく「意味」に即した要素（`header`, `main`, `article` など）を選ぶ書き方。 |
| ランドマーク | ページ内の主要な領域（ヘッダー、メイン、ナビなど）を支援技術が辿りやすくする構造。 |
| `aria-label` | 視覚的ラベルが不十分な場合に、支援技術向けの名前を付与する WAI-ARIA 属性。 |
| `role` | 要素の役割を明示する属性。`role="main"` はメインコンテンツ領域であることを強調する。 |
| `data-*` 属性 | 独自データを HTML に埋め込むための属性。スクリプトやテストでキー・バリューを読み取れる。 |
| E2E テスト | ブラウザ操作から画面遷移・表示までを end-to-end で検証する自動テスト。 |
