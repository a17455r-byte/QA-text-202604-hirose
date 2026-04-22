# プロンプト（依頼内容）

以下のWebページの要素を分析し、テスト自動化で要素を特定するためのCSS Selectorを生成してください。

@Day13-15/Day15/演習用/Day15_演習用_実践演習用ページ.html

特定したい要素：

1. ログインボタン
2. 商品検索ボックス
3. カートアイコン
4. 商品一覧の各商品カード
5. ページネーションの「次へ」ボタン

要件：

- ページ内で一意に要素を特定できる
- 変更されにくい属性を使う
- 読みやすく、保守しやすい
- 複数の候補を提示し、推奨するものを明示

出力形式：Markdown形式で、各要素ごとに見出しと箇条書きを使用してください  
data-testidがある場合に加え、ない場合の候補も1つ出してください

---

# AI回答：実践演習用ページの要素分析と CSS Selector

対象ファイルは `Day13-15/Day15/演習用/Day15_演習用_実践演習用ページ.html` です。ヘッダー・一覧・ページネーションに `data-testid` や `id` が付与されています。

---

## 1. ログインボタン

- **推奨**: `[data-testid="login-button"]`
  - テスト用フックとして明示的で、文言「ログイン」やクラス変更の影響を受けにくい。
- **候補**: `#login-button`
  - 短く一意。`id` は文書内で一意である前提。
- **data-testid が無い場合の代替（1つ）**: `#login-button`
  - 同一HTMLでは `id` が付いているため、`data-testid` が無くても安定して特定しやすい。

---

## 2. 商品検索ボックス

- **推奨**: `[data-testid="product-search"]`
  - 検索欄であることが明確。プレースホルダ文言変更に強い。
- **候補**: `#product-search`
  - `type="search"` の入力欄を `id` で一意に特定。
- **data-testid が無い場合の代替（1つ）**: `#product-search`
  - `id="product-search"` がマークアップ上で一意のため。

---

## 3. カートアイコン

- **推奨**: `[data-testid="cart-icon"]`
  - カート導線専用のフックとして分かりやすい。
- **候補**: `#cart-icon`
  - アンカー要素に `id` が付与されており一意。
- **data-testid が無い場合の代替（1つ）**: `a[aria-label="カート"]`
  - `aria-label="カート"` で意味づけされているため、アクセシビリティ属性に寄せた指定（文言変更には注意）。

---

## 4. 商品一覧の各商品カード

- **推奨（一覧としてまとめて取得）**: `[data-testid="product-list"] .product-card`
  - リスト領域を `data-testid` で固定し、その中のカードだけを列挙。一覧のラッパー変更に強い。
- **候補**: `#product-list > li.product-card`
  - `ul#product-list` の直下の `li` に限定し、子要素の深さが変わりにくい。
- **1枚のカードを個別に指す場合（例）**: `.product-card[data-product-id="1"]`
  - `data-product-id` で商品単位に一意。ループやインデックスの代わりに使える。
- **data-testid が無い場合の代替（1つ）**: `#product-list .product-card`
  - 一覧の `id` でスコープし、各カードは `class="product-card"` で取得（複数ヒットは「各カード」の意図どおり）。

**補足**: 「各商品カード」は **複数要素** にマッチするセレクタです。E2Eでは `querySelectorAll` 相当や `locator` の `nth()`、または上記 `data-product-id` で個別指定します。

---

## 5. ページネーションの「次へ」ボタン

- **推奨**: `[data-testid="pagination-next"]`
  - 「次へ」リンク専用のフック。文言が「次へ」から変わっても追従しやすい。
- **候補**: `nav[data-testid="pagination"] a.next`
  - ページネーション領域内で `class="next"` に限定。`data-testid` を2段で使う。
- **data-testid が無い場合の代替（1つ）**: `nav[aria-label="ページネーション"] a.next`
  - `nav` の `aria-label` とクラス `next` の組み合わせ（`aria-label` 文言変更には注意）。

---

## まとめ

| # | 要素 | 推奨セレクタ | data-testid 無しの代替（1つ） |
|---|------|----------------|--------------------------------|
| 1 | ログインボタン | `[data-testid="login-button"]` | `#login-button` |
| 2 | 商品検索ボックス | `[data-testid="product-search"]` | `#product-search` |
| 3 | カートアイコン | `[data-testid="cart-icon"]` | `a[aria-label="カート"]` |
| 4 | 各商品カード | `[data-testid="product-list"] .product-card` | `#product-list .product-card` |
| 5 | 「次へ」ボタン | `[data-testid="pagination-next"]` | `nav[aria-label="ページネーション"] a.next` |
