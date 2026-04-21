# 実践演習用サンプル（セクション4用）- Day14

本ドキュメントは、Day 14「Web基礎技術　JavaScriptとDOM操作」の**セクション4「実践：動的要素の操作演習」**で使用するデータです。ここで用意したサンプルのみで実践演習を行います。

## 使い方

- **ステップ1・2・3（4.1 実際のWebページでのDOM操作）**: **Day14_演習用_実践演習用ページ.html** をブラウザで開き、開発者ツールのConsoleにテキストのコード例を入力して実行してください。
- **演習4（4.2 動的要素の分析）**: 下の「動的要素を生成しているJavaScript（コピー用）」をプロンプトに貼り付けてAIに分析させてください。
- **演習5（4.3）**: テキストのプロンプト例のまま、AIにテスト観点の整理をさせてください。対象ページは実践演習用ページ.html を想定してよいと本文に記載されています。

---

## 動的要素を生成しているJavaScript（演習4用・コピー用）

演習4のプロンプト例の「[JavaScriptコードを貼り付け]」の位置に、以下を貼り付けてください。

```javascript
// 動的要素の生成（createElement / appendChild）
document.addEventListener("DOMContentLoaded", function () {
    var addBtn = document.querySelector("#add-btn");
    var area = document.getElementById("dynamic-area");
    var count = 0;
    addBtn.addEventListener("click", function () {
        count++;
        var p = document.createElement("p");
        p.textContent = "追加された項目 " + count;
        p.className = "dynamic-item";
        area.appendChild(p);
    });
});
```

---

**想定用途**: Day 14 セクション4「実践」全体。本サンプルと「Day14_演習用_実践演習用ページ.html」で実践演習を完結できます。
