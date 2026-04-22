# Day15 DOM操作 穴埋め問題と解答

DOM操作の実践（表示/非表示、リアルタイム表示、リスト追加・削除）を自力で書けるように、穴埋め問題と解答をまとめる。

---

## 1. HTML（穴埋め）

```html
<!-- ① 表示/非表示 -->
<div id="____1____">ここの表示/非表示を切り替えたい</div>
<button id="____2____" type="button">表示/非表示</button>

<hr>

<!-- ② リアルタイム表示 -->
フォームの入力値をリアルタイムコピー
<form>
  入力：<input id="____3____" type="text">
</form>

<hr>

コピーした値を表示するエリア
<div id="____4____"></div>

<!-- ③ リスト追加・削除 -->
<ol id="____5____">
  <li>a <button type="button" class="delete-btn">削除</button></li>
  <li>b <button type="button" class="delete-btn">削除</button></li>
</ol>

<input id="____6____" type="text" name="listword"><br>
<button id="____7____" type="button">リスト追加</button>
```

---

## 2. JavaScript（穴埋め）

```html
<script>
  // 要素取得
  const toggleTarget = document.getElementById("____1____");
  const toggleBtn    = document.getElementById("____2____");

  const liveInput    = document.getElementById("____3____");
  const liveArea     = document.getElementById("____4____");

  const listEl       = document.getElementById("____5____");
  const addInput     = document.getElementById("____6____");
  const addBtn       = document.getElementById("____7____");

  // 1. 表示/非表示切り替え
  toggleBtn.addEventListener("click", () => {
    if (toggleTarget.style.display === "none") {
      toggleTarget.style.display = "____8____";
    } else {
      toggleTarget.style.display = "____9____";
    }
  });

  // 2. 入力値をリアルタイム表示
  liveInput.addEventListener("____10____", () => {
    liveArea.textContent = liveInput.____11____;
  });

  // 3-1. リスト追加
  addBtn.addEventListener("click", () => {
    const text = addInput.value.trim();
    if (text === "") return;

    const li = document.createElement("____12____");
    li.textContent = text + " ";

    const delBtn = document.createElement("button");
    delBtn.type = "button";
    delBtn.className = "delete-btn";
    delBtn.textContent = "削除";

    li.appendChild(delBtn);
    listEl.appendChild(li);

    addInput.value = "";
  });

  // 3-2. リスト削除（イベント委譲）
  listEl.addEventListener("click", (e) => {
    if (!e.target.classList.contains("____13____")) return;
    const li = e.target.closest("____14____");
    if (li) li.remove();
  });
</script>
```

---

## 3. 解答

| 番号 | 解答例 |
|---|---|
| 1 | `toggle-target` |
| 2 | `toggle-btn` |
| 3 | `live-input` |
| 4 | `disp-area` |
| 5 | `item-list` |
| 6 | `list-input` |
| 7 | `add-btn` |
| 8 | `block` |
| 9 | `none` |
| 10 | `input` |
| 11 | `value` |
| 12 | `li` |
| 13 | `delete-btn` |
| 14 | `li` |

※ `1〜7` のID名はプロジェクト内で一貫していれば別名でも可。  
※ `8` と `9` は、`none` と `block` を逆にするとトグルが成立しないので注意。

---

## 4. 完成形（確認用）

```javascript
toggleBtn.addEventListener("click", () => {
  if (toggleTarget.style.display === "none") {
    toggleTarget.style.display = "block";
  } else {
    toggleTarget.style.display = "none";
  }
});

liveInput.addEventListener("input", () => {
  liveArea.textContent = liveInput.value;
});
```

