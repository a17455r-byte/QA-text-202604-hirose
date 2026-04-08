# サンプル フォーム検証スクリプト JavaScript（演習用サンプル）

本ドキュメントは、Day 14「Web基礎技術　JavaScriptとDOM操作」演習1「JavaScriptコードの分析」用のサンプルです。以下のJavaScriptコードをコピーして、Day14のプロンプト例の「JavaScriptコードを貼り付け」の位置に貼り付けて実行してください。

---

## 演習用サンプルJavaScript（コピー用）

```javascript
// 定数（再代入不可）
const MAX_LENGTH = 100;
const REQUIRED_FIELDS = ["name", "email"];

// 変数（再代入可能）
let errorCount = 0;
var formElement = null;  // レガシーな宣言（説明用）

// オブジェクトの定義とプロパティアクセス
const messages = {
  required: "必須項目です",
  tooLong: "文字数が多すぎます",
  invalidEmail: "メールアドレスの形式が不正です"
};

// 関数の定義（引数と戻り値）
function validateLength(value, max) {
  if (value.length > max) {
    return false;
  }
  return true;
}

function showError(fieldId, message) {
  const field = document.getElementById(fieldId);
  if (field) {
    field.classList.add("error");
    const span = document.createElement("span");
    span.className = "error-message";
    span.textContent = message;
    field.parentNode.appendChild(span);
  }
}

// 制御構文（if、for）
function validateForm() {
  errorCount = 0;
  for (let i = 0; i < REQUIRED_FIELDS.length; i++) {
    const fieldId = REQUIRED_FIELDS[i];
    const field = document.getElementById(fieldId);
    if (!field || !field.value.trim()) {
      showError(fieldId, messages.required);
      errorCount++;
    }
  }
  return errorCount === 0;
}

// DOMの読み込み完了後にイベントリスナーを登録
document.addEventListener("DOMContentLoaded", function () {
  formElement = document.getElementById("contact-form");
  if (formElement) {
    formElement.addEventListener("submit", function (event) {
      event.preventDefault();
      if (!validateForm()) {
        event.preventDefault();
      }
    });
  }
});
```

---

**想定用途**: Day 14 演習1「JavaScriptコードの分析」用。変数・関数・オブジェクト・制御構文・イベント処理の各観点と、テスト設計への示唆を分析するためのサンプルです。
