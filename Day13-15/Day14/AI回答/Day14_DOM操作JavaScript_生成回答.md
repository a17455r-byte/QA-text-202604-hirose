あなたは経験豊富なQAエンジニアです。  
以下の要件に基づいて、DOM操作のJavaScriptコードを生成してください。

**要件：**  
- ボタンをクリックすると、テキストが変更される  
- フォームの入力値を取得して表示する  
- 要素の表示/非表示を切り替える  

**出力形式：**  
- 完全に動作するJavaScriptコード  
- 各処理の説明コメント  
- テスト観点の説明  

**保存先:** `Day13-15/Day14/AI回答`（本ファイル）

---

## 成果物の場所

完全に動作するサンプルは **単一 HTML ファイル** として次にあります。

- `Day13-15/Day14/演習用/Day14_DOM操作_サンプル.html`  
  - 上記要件を満たす **HTML + CSS + JavaScript** を1ファイルにまとめています。ブラウザで開くだけで動作確認できます。  
  - ページ下部に **テスト観点の説明（QA）** セクションを記載しています。

---

## JavaScript 本体（コピー用・説明コメント付き）

以下は `Day14_DOM操作_サンプル.html` 内の `<script>` と同一のロジックです。DOM が存在するページで読み込めば動作します（対応する `id` が必要です）。

```javascript
(function () {
  "use strict";

  // ---------------------------------------------------------------------------
  // DOM の準備が終わってから実行（script が body 末尾でも安全な書き方）
  // ---------------------------------------------------------------------------
  document.addEventListener("DOMContentLoaded", function () {

    // ----- ① ボタンクリックでテキストを変更 -----
    const changeTextBtn = document.getElementById("change-text-btn");
    const displayText = document.getElementById("display-text");
    // クリック回数を観測しやすくするためのカウンタ（要件の「変更」を明確にする）
    let textChangeCount = 0;

    changeTextBtn.addEventListener("click", function () {
      textChangeCount += 1;
      // textContent は HTML を解釈せず文字列として代入する（安全にテキストだけ更新）
      displayText.textContent =
        "ボタンが押されました（" + textChangeCount + "回目）。テキストは JavaScript で更新されています。";
    });

    // ----- ② フォームの入力値を取得して表示 -----
    const showValuesBtn = document.getElementById("show-values-btn");
    const userNameInput = document.getElementById("user-name");
    const userEmailInput = document.getElementById("user-email");
    const outputArea = document.getElementById("output-area");

    showValuesBtn.addEventListener("click", function () {
      // input の .value で現在の入力文字列を取得（空文字のときもそのまま）
      const name = userNameInput.value;
      const email = userEmailInput.value;
      const lines = [
        "お名前: " + name,
        "メール: " + email
      ];
      outputArea.textContent = lines.join("\n");
    });

    // ----- ③ 要素の表示 / 非表示を切り替え -----
    const toggleBtn = document.getElementById("toggle-btn");
    const togglePanel = document.getElementById("toggle-panel");

    toggleBtn.addEventListener("click", function () {
      const isHidden = togglePanel.classList.contains("hidden");
      if (isHidden) {
        // 表示する: hidden クラスを外し、ネイティブの hidden 属性も外す
        togglePanel.classList.remove("hidden");
        togglePanel.removeAttribute("hidden");
        toggleBtn.setAttribute("aria-expanded", "true");
        toggleBtn.textContent = "パネルを隠す";
      } else {
        // 非表示にする
        togglePanel.classList.add("hidden");
        togglePanel.setAttribute("hidden", "");
        toggleBtn.setAttribute("aria-expanded", "false");
        toggleBtn.textContent = "パネルを表示する";
      }
    });
  });
})();
```

### 対応する HTML の `id`（抜粋）

| 用途 | 主な `id` |
|------|-------------|
| テキスト変更 | `change-text-btn`, `display-text` |
| 入力取得・表示 | `user-name`, `user-email`, `show-values-btn`, `output-area` |
| 表示切替 | `toggle-btn`, `toggle-panel` |

CSS では `.hidden { display: none !important; }` を定義し、パネル初期状態に `class="hidden"` と `hidden` 属性を付与しています。

---

## テスト観点の説明（要約）

| 観点 | 確認内容 |
|------|----------|
| テキスト変更 | 初回・連続クリックで `#display-text` が意図どおり更新されるか。 |
| 入力値表示 | 空欄・通常文字・長文などで `#output-area` に正しく反映されるか。`textContent` 利用により HTML インジェクションは起きにくい。 |
| 表示切替 | クリックのたびに表示が切り替わるか。`aria-expanded` と実表示が一致するか。キーボード（Enter / Space）でもボタンが操作できるか。 |
| 回帰 | `id` 変更や要素削除時にコンソールエラーが出ないか。 |

詳細は `Day14_DOM操作_サンプル.html` 内の **「テスト観点の説明（QA）」** セクションを参照してください。
