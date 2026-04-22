# DOM操作の実践例

ブラウザ上の JavaScript で **DOM**（文書のオブジェクト木）を扱うときの、取得・更新・生成・イベント・E2E 観点を1資料に整理した。

---

## 1. 要素の取得方法

`document` を起点に、id・セレクタ・タグ名・クラス名でノードを取る。戻り値の型（**1件** か **集合** か）に注意する。

| API | 戻り値 | 説明 |
|-----|--------|------|
| `getElementById(id)` | 要素 または `null` | `id` は文書内で**一意**想定。古くから使われる。 |
| `getElementsByClassName(names)` | **HTMLCollection**（ライブ） | クラスが一致する**すべて**（複合クラス可）。配列ではない。 |
| `getElementsByTagName(localName)` | **HTMLCollection** | タグ名が一致する**すべて**（`"*"` は全要素）。 |
| `querySelector(selectors)` | 要素 または `null` | **CSS セレクタ**のうち、**先頭1件**（文書の深さ走査順に依存）。 |
| `querySelectorAll(selectors)` | **NodeList**（多くの場合静的） | 条件に合う**すべて** → `forEach` 可。E2E で**件数**確認にも使いやすい。 |

**コード例（ブラウザ / DevTools Console で実行可）**

```html
<div id="app" class="root">
  <p class="item" data-id="1">A</p>
  <p class="item" data-id="2">B</p>
  <p class="other">C</p>
</div>
```

```javascript
// 1) ID
const app = document.getElementById("app");
// 2) 子の最初の1件
const firstItem = app.querySelector(".item");
// 3) すべての .item
const items = app.querySelectorAll(".item");
items.forEach((el) => console.log(el.textContent));

// 4) 属性付き
document.querySelector('[data-id="2"]');

// 5) ライブ collection の例（子ノードの変化に追従する）
const live = document.getElementById("app").getElementsByClassName("item");
```

**扱いの注意**

- `getElementsByClassName` / `getElementsByTagName` の **HTMLCollection** は、ループ中にDOMが変わると**長さが変わる**ことがある。ループは「スナップショット化」`Array.from(…)` や `for (let i = collection.length - 1; i >= 0; i--)` 等で工夫する。
- **セレクタ**は E2E の `locator('…')` と**同系統**の記法。テスト用フック `data-testid` を付けて `querySelector('[data-testid="x"]')` すると、アプリとテストの言葉を揃えやすい。

---

## 2. 要素の操作方法

取得した**要素1つ**に対して、**テキスト・中身（HTML）・属性・クラス・表示用スタイル**を変える。

### 2.1 内容（テキストと HTML）

| プロパティ / メソッド | 用途 | 例 |
|------------------------|------|-----|
| `textContent` | **子孫含む**テキスト。HTMLタグは**展開されない**（挿入されない） | `el.textContent = "純粋に表示";` |
| `innerHTML` | 文字列を **HTML として解釈** して中身を置き換え。**XSS** リスクに注意 | `el.innerHTML = "<strong>太字</strong>";` |
| `innerText` | **レンダ後の見た目**に近いテキスト取得（挙動はブラウザ依存要確認） | 可読性デバッグ用 |

```javascript
const p = document.querySelector("#app .item");
p.textContent = "更新済み";
```

### 2.2 属性

| 使い方 | 例 |
|--------|-----|
| `el.getAttribute("name")` / `el.setAttribute("name", "value")` / `el.removeAttribute("name")` | 任意の属性。`data-foo` も同様。 |
| `el.id` / `el.className` / `el.name` など | 主要プロパティは専用プロパティで読み書き可。`class` は `className`。 |
| `el.dataset.fooBar` | `data-foo-bar` を **キャメル** でアクセス。 |

```javascript
el.setAttribute("aria-hidden", "true");
el.setAttribute("data-testid", "row-1");
el.dataset.testid = "row-1"; // data-testid
```

### 2.3 スタイル

| 使い方 | 例 |
|--------|-----|
| `el.style.setProperty("display", "none")` / `el.style.display = "none"` | **インライン**スタイル1件。CSS変数: `el.style.setProperty("--x", "1px")` |
| `el.classList.add("hidden")` / `remove` / `toggle` / `contains` | クラスで**見出し**を分ける方が、保守性・テスト上よい場面が多い。 |

```javascript
el.style.color = "red";
el.classList.add("is-error");
el.classList.toggle("is-open", true);
```

---

## 3. 要素の生成と追加

**作成** `createElement` → **中身を詰める**（`textContent` や子を追加）→ **場所に取り付ける**（`append` / `appendChild` 等）。

```javascript
const li = document.createElement("li");
li.textContent = "新しい項目";
li.className = "item";
li.setAttribute("data-id", "99");

const list = document.getElementById("my-list");
list.appendChild(li);         // 末尾
// または: list.append(li)     // 複数可、文字列（テキストノード）も可

// 挿入位置を指定
const first = list.firstElementChild;
list.insertBefore(li, first);
```

| メソッド | 説明 |
|----------|------|
| `parent.appendChild(node)` | `node` を**子の末尾**に1つ。 |
| `parent.append(…nodes)` | **複数**・`string` も可（テキストノードになる）。 |
| `parent.prepend(…)` | 先頭へ。 |
| `parent.removeChild(node)` / `node.remove()` | 削除。`remove()` は**自分自身**。 |
| `el.replaceWith(node)` / `parent.replaceChild(new, old)` | 置き換え。 |

**断片**でまとめて挿入したいとき: `const frag = document.createDocumentFragment();` に子を積み、`list.append(frag);` すると1回の差し替えに近い扱いになる（パフォーマンス都合で使うことがある）。

---

## 4. イベント処理の実装例

ユーザー操作・フォーム・読み込み等を **`addEventListener(type, handler, options?)`** で受ける。**推奨**（同一要素に複数ハンドラを重ねやすい）。

```html
<button id="btn" type="button">実行</button>
<form id="f" action="/search" method="get">
  <input name="q" id="q" type="search" />
  <button type="submit">検索</button>
</form>
```

```javascript
// クリック
document.getElementById("btn").addEventListener("click", (ev) => {
  console.log("target:", ev.currentTarget, "x:", ev.clientX);
});

// フォーム送信: 画面遷移を防いで自前処理
document.getElementById("f").addEventListener("submit", (ev) => {
  ev.preventDefault();
  const q = document.getElementById("q");
  const value = q.value.trim();
  console.log("search:", value);
});

// 値が変わった / 外れた
document.getElementById("q").addEventListener("change", () => {
  console.log("change");
});
document.getElementById("q").addEventListener("blur", () => {
  console.log("blur");
});
```

- **二重登録**に注意: 同じ関数参照でないと何度も足せる。`{ once: true }` で1回限り。  
- **委譲**（子が増減）: 親1つに `click` を生やし `event.target` が `button` かどうか判別する。一覧が動的な画面で有効。  

```javascript
document.getElementById("app").addEventListener("click", (e) => {
  const t = e.target;
  if (!(t instanceof Element)) return;
  const del = t.closest("button[data-action='delete']");
  if (del) {
    e.preventDefault();
    // 削除処理
  }
});
```

---

## 5. テスト自動化での活用例

DOM 操作の知識は、E2E で**なぜ待てば通るのか**・**なぜ手動の Console で切り分けするか**に直結する。

| 目的 | 例 / 方針 |
|------|------------|
| **動的に現れた**要素 | JS が `appendChild` する**後**にだけ存在する。テストは **出現待ち**（`locator(…).waitFor` や Playwright の自動待機）を前提に。 |
| **同じ挙動を**ページ内**で**再現** | `page.evaluate(() => document.querySelector('…')?.textContent)` で、**本番の DOM** に対し読み取り専用の検証。 |
| **ID / data-testid** | アプリ側が上記 API で `setAttribute` していると、E2E の**セレクタ**と一致。 |
| **隠し要素** | `style.display` / `classList` による非表示。`click` できない理由の切り分けに。 |

**Playwright 例（イメージ）**（詳細操作は Day29 等のカリキュラムで扱う想定）

```javascript
// 1) セレクタ（DOM 取得と同じ発想の文字列）
await page.locator('[data-testid="save"]').click();

// 2) 動的追加直後: "現れる"まで待てる Locator
await expect(page.locator("#my-list .item").last()).toBeVisible();

// 3) 画面内の検証: evaluate で DOM から直接読む
const count = await page.evaluate(
  () => document.querySelectorAll("#my-list .item").length
);
expect(count).toBe(3);
```

- **Selenium** 等でも、「**DOM に何があるか**」の説明は同じ。失敗時は**開発者ツール**で、当該セレクタの **querySelector** が何に当たるか**Console で試す**と、ロケータ修正が速い。  

---

## 参考

- 網羅的な教科書: `Day13-15/テキスト/Day14_Web基礎技術_JavaScriptとDOM操作.md`  
- 要素の**特定**（CSS セレクタ）: `Day15_Web基礎技術_CSS_SelectorとWebページ分析.md`
