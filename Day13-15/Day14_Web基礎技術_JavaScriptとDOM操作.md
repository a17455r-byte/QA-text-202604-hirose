# Day 14: Web基礎技術 - JavaScriptとDOM操作

## 📋 概要

本日は、Day 13で学習したHTML/CSSに続き、「JavaScript」の基礎と「DOM操作」を学習します。
JavaScriptはWebページに動的な動作を追加する言語で、QAエンジニアがテスト自動化を行う際に重要な知識です。
AIを活用しながら、JavaScriptの基礎とDOM操作を習得します。

**所要時間**: 1日（約8時間）  
**AI使用時間目標**: 2時間以上  
**成果物**: JavaScript基礎の理解レポート、DOM操作コード例

---

## 🎯 学習目標

本日の学習を通じて、以下のことができるようになります：

- ✅ **JavaScriptの基礎理解**: JavaScriptの基本的な構文と概念を理解できる
- ✅ **DOMの理解**: DOM（Document Object Model）の構造と操作を理解できる
- ✅ **DOM操作の実践**: JavaScriptを使ってDOM要素を操作できる
- ✅ **テスト設計への活用**: JavaScriptとDOM操作の知識を、テスト設計に活用できる

---

## 📚 本日の流れ

| フェーズ | 内容 |
| :--- | :--- |
| **1. JavaScriptの基礎理解** | JavaScriptの構文、変数、関数、オブジェクトの理解 |
| **2. DOMの基礎理解** | DOMの構造、要素の取得、操作の理解 |
| **3. DOM操作の実践** | AIにDOM操作コードを生成させ、実践的に操作する |
| **4. 実践：動的要素の操作演習** | 実際のWebページでDOM操作を実践 |
| **5. まとめ & 成果物作成** | 本日の振り返りと、理解レポート・コード例の作成 |

---

## 📝 1. JavaScriptの基礎理解

### 1.1 JavaScriptとは？

JavaScriptは、Webページに動的な動作を追加するプログラミング言語です。

#### JavaScriptの役割

- **動的な動作**: ボタンクリック、フォーム送信、アニメーションなど
- **DOM操作**: HTML要素の取得、変更、追加、削除
- **イベント処理**: ユーザーの操作（クリック、入力など）に反応
- **API通信**: サーバーとの通信（Ajax、Fetch APIなど）

#### JavaScriptの重要性（QAエンジニアの視点）

- **テスト自動化**: テスト自動化ツール（Playwright、Seleniumなど）でJavaScriptを実行
- **動的要素の理解**: JavaScriptで動的に生成される要素を理解
- **イベント処理の理解**: ユーザー操作の処理を理解
- **デバッグ**: 開発者ツールのConsoleでJavaScriptを実行・デバッグ

### 1.2 JavaScriptの基本構文

JavaScriptの基本的な構文を理解します。

#### 変数とデータ型

```javascript
// 変数の宣言
let name = "山田太郎";  // 文字列
let age = 30;           // 数値
let isActive = true;    // 真偽値

// 定数の宣言
const PI = 3.14159;
```

#### 関数

```javascript
// 関数の定義
function greet(name) {
    return "こんにちは、" + name + "さん";
}

// 関数の呼び出し
greet("山田太郎");  // "こんにちは、山田太郎さん"
```

#### オブジェクト

```javascript
// オブジェクトの定義
let user = {
    name: "山田太郎",
    age: 30,
    email: "yamada@example.com"
};

// プロパティへのアクセス
user.name;  // "山田太郎"
```

### 1.3 AIにJavaScriptを説明させる

実際のJavaScriptコードをAIに分析させ、構文を理解します。

#### 演習1: JavaScriptコードの分析

**本日の演習で使用するJavaScript**: 演習1では、**演習用/Day14_演習用_サンプルJavaScript.md**（フォーム検証のサンプルスクリプト）を使用します。このファイルを開き、JavaScriptコード部分をコピーしてプロンプト例の「JavaScriptコードを貼り付け」の位置に貼り付けて実行してください。

**プロンプト例**（演習用/Day14_演習用_サンプルJavaScript.md の内容を使用）:
```
あなたは経験豊富なQAエンジニアです。
以下のJavaScriptコードを分析してください。

[ここに 演習用/Day14_演習用_サンプルJavaScript.md のJavaScriptコードを貼り付け]

分析観点：
1. 変数とデータ型（let、const、varの違い、データ型）
2. 関数（関数の定義、引数、戻り値）
3. オブジェクト（オブジェクトの定義、プロパティへのアクセス）
4. 制御構文（if文、for文、while文など）
5. イベント処理（addEventListener、イベントハンドラなど）
6. テスト設計への示唆（テスト観点、テスト自動化での活用方法）

出力形式：Markdown形式で、各観点ごとに見出しと箇条書きを使用してください
```

### 1.4 JavaScriptの主要な概念

QAエンジニアが知っておくべき主要な概念を理解します。

#### 主要な概念

- **非同期処理**: `async/await`、`Promise`、`setTimeout`など
- **配列操作**: `map`、`filter`、`forEach`など
- **イベント**: `click`、`submit`、`change`など
- **エラーハンドリング**: `try/catch`、エラーメッセージ

---

## 🌳 2. DOMの基礎理解

### 2.1 DOMとは？

DOM（Document Object Model）は、HTMLドキュメントをオブジェクトとして表現したものです。

#### DOMの役割

- **HTMLの表現**: HTML要素をJavaScriptで操作できる形で表現
- **要素の取得**: 特定の要素を取得
- **要素の操作**: 要素の内容、属性、スタイルを変更
- **要素の追加・削除**: 新しい要素を追加、既存の要素を削除

#### DOMの重要性（QAエンジニアの視点）

- **要素の特定**: テスト自動化で要素を特定する際の根拠
- **動的要素の理解**: JavaScriptで動的に生成される要素を理解
- **操作の理解**: ユーザー操作がどのようにDOMに反映されるかを理解

### 2.2 DOMの構造

DOMは、ツリー構造でHTMLを表現します。

#### DOMツリーの構造

```html
<html>
  <head>
    <title>ページタイトル</title>
  </head>
  <body>
    <div id="container">
      <h1>見出し</h1>
      <p>段落</p>
    </div>
  </body>
</html>
```

このHTMLは、以下のようなDOMツリーになります：

```
html
├── head
│   └── title
│       └── "ページタイトル"
└── body
    └── div#container
        ├── h1
        │   └── "見出し"
        └── p
            └── "段落"
```

### 2.3 要素の取得

DOM要素を取得する方法を理解します。

#### 要素の取得方法

```javascript
// IDで取得
document.getElementById("container");

// クラス名で取得（最初の1つ）
document.querySelector(".class-name");

// クラス名で取得（すべて）
document.querySelectorAll(".class-name");

// タグ名で取得
document.getElementsByTagName("div");

// セレクタで取得（最初の1つ）
document.querySelector("#container .class-name");

// セレクタで取得（すべて）
document.querySelectorAll("#container .class-name");
```

### 2.4 要素の操作

取得した要素を操作する方法を理解します。

#### 要素の操作

```javascript
// 要素の取得
let element = document.getElementById("container");

// 内容の変更
element.textContent = "新しいテキスト";
element.innerHTML = "<p>新しいHTML</p>";

// 属性の取得・設定
element.getAttribute("id");
element.setAttribute("class", "new-class");

// スタイルの変更
element.style.color = "red";
element.style.backgroundColor = "blue";

// クラスの追加・削除
element.classList.add("new-class");
element.classList.remove("old-class");
element.classList.toggle("active");
```

---

## 🛠️ 3. DOM操作の実践

### 3.1 AIにDOM操作コードを生成させる

AIを活用して、DOM操作コードを生成します。

#### 演習2: DOM操作コードの生成

**プロンプト例**:
```
あなたは経験豊富なQAエンジニアです。
以下の要件に基づいて、DOM操作のJavaScriptコードを生成してください。

要件：
- ボタンをクリックすると、テキストが変更される
- フォームの入力値を取得して表示する
- 要素の表示/非表示を切り替える

出力形式：
- 完全に動作するJavaScriptコード
- 各処理の説明コメント
- テスト観点の説明
```

### 3.2 イベント処理の理解

イベント処理の方法を理解します。

#### イベントの種類

- **click**: クリックイベント
- **submit**: フォーム送信イベント
- **change**: 入力値変更イベント
- **focus**: フォーカスイベント
- **blur**: フォーカス解除イベント

#### イベントハンドラの登録

```javascript
// addEventListenerを使った方法（推奨）
element.addEventListener("click", function() {
    console.log("クリックされました");
});

// インライン属性を使った方法
<button onclick="handleClick()">クリック</button>
```

### 3.3 動的要素の生成

JavaScriptで動的に要素を生成する方法を理解します。

#### 要素の生成と追加

```javascript
// 新しい要素を作成
let newElement = document.createElement("div");
newElement.textContent = "新しい要素";
newElement.className = "new-class";

// 要素を追加
let container = document.getElementById("container");
container.appendChild(newElement);

// 要素を削除
container.removeChild(newElement);
```

### 3.4 実践的なDOM操作コード例

実際に使えるDOM操作コード例を作成します。

#### 演習3: 実践的なコード例の作成

**プロンプト例**:
```
以下のような機能を持つDOM操作コードを生成してください。

機能：
1. ボタンクリックで要素の表示/非表示を切り替える
2. フォーム入力値をリアルタイムで表示する
3. リストに項目を追加・削除できる

出力形式：
- 完全に動作するHTML + JavaScriptコード
- 各機能の説明
- テスト観点の説明
```

---

## 🏃 4. 実践：動的要素の操作演習

### 4.1 実際のWebページでのDOM操作

**本セクションで使用するデータ**: **演習用/Day14_演習用_実践演習用ページ.html** をブラウザで開き、そのページを対象にDOM操作を実践します。

- **ステップ1・2・3**: **演習用/Day14_演習用_実践演習用ページ.html** を開いた状態で、開発者ツールのConsoleに以下またはテキストのコード例を入力して実行してください。ページには `header`、`button`、`form`、`h1`、`class="element"` の要素が含まれています。

#### ステップ1: 要素の取得と確認

開発者ツールのConsoleを使って、要素を取得します。

```javascript
// 要素の取得
let header = document.querySelector("header");
let buttons = document.querySelectorAll("button");
let form = document.querySelector("form");

// 要素の確認
console.log(header);
console.log(buttons);
console.log(form);
```

#### ステップ2: 要素の操作

取得した要素を操作します。（実践演習用ページ.html では `h1`、`button`、`.element` が存在します。）

```javascript
// テキストの変更
let title = document.querySelector("h1");
title.textContent = "新しいタイトル";

// スタイルの変更
let button = document.querySelector("button");
button.style.backgroundColor = "red";

// クラスの追加
let element = document.querySelector(".element");
element.classList.add("active");
```

#### ステップ3: イベントの確認

イベントが正しく動作するか確認します。実践演習用ページには **「イベント確認用」** ボタン（id="event-check-btn"）があります。このボタンにはもともとリスナーが付いていないので、コンソールから追加したリスナーだけが反応し、クリック時に「ボタンがクリックされました」が表示されます。

```javascript
// イベント確認用ボタンにリスナーを追加（#event-check-btn を使うと確実）
let btn = document.querySelector("#event-check-btn");
btn.addEventListener("click", function() {
    console.log("ボタンがクリックされました");
});
```

上記をコンソールで実行したあと、「イベント確認用」ボタンをクリックすると、コンソールに「ボタンがクリックされました」と表示されます。

### 4.2 動的要素の理解

JavaScriptで動的に生成される要素を理解します。

#### 演習4: 動的要素の分析

**本日の演習で使用するJavaScript**: 演習4では、**演習用/Day14_演習用_実践演習用サンプル.md** の「動的要素を生成しているJavaScript（コピー用）」を使用します。このコードは実践演習用ページ.html 内のスクリプトと同じ内容です。コピーしてプロンプトに貼り付けてください。

**プロンプト例**（演習用/Day14_演習用_実践演習用サンプル.md のJavaScriptを貼り付けて使用）:
```
以下のWebページのJavaScriptコードを分析し、動的に生成される要素を特定してください。

[ここに 演習用/Day14_演習用_実践演習用サンプル.md の「動的要素を生成しているJavaScript」を貼り付け]

分析観点：
1. 動的に生成される要素（createElement、appendChildなど）
2. イベント処理（addEventListener、イベントハンドラなど）
3. 要素の変更（textContent、innerHTML、styleなど）
4. テスト設計への示唆（動的要素のテスト観点）

出力形式：Markdown形式で、各観点ごとに見出しと箇条書きを使用してください
```

### 4.3 テスト自動化での活用

DOM操作の知識を、テスト自動化に活用します。

#### テスト自動化での活用

- **要素の特定**: セレクタを使って要素を特定
- **操作の実行**: クリック、入力などの操作を実行
- **状態の確認**: 要素の状態（表示/非表示、有効/無効など）を確認

#### 演習5: テスト観点の整理（DOM操作の知識をテスト設計に活かす）

本日はまだPlaywrightの講義は行っていません。ここでは、DOM操作で学んだ「要素の特定・操作・状態確認」を、**テスト観点として整理**する演習にします。のちにテスト自動化（Playwrightなど）を学ぶときの土台になります。

**プロンプト例**（実践演習用ページ.html を想定してよい）:
```
以下のようなWebページをテストするときの観点を整理してください。

ページの機能：
- ボタンのクリックで動的に要素が追加される
- フォームへの入力がある

本日学んだDOMの考え方（要素の取得・操作・イベント・動的生成）を踏まえて、次の形式で出力してください。

1. 確認すべき操作：どの要素を、どの順で操作するか（例：どのボタン、どの入力欄）
2. 確認すべき表示・状態：操作の前後で、どの要素の表示や状態（表示/非表示、内容）を確認すべきか
3. 動的要素について：動的に追加される要素をテストするとき、どのような点に気をつけるか（タイミング・識別方法など）
4. テスト観点のまとめ：上記を踏まえたテスト観点の箇条書き

出力形式：Markdown形式で、見出しと箇条書きを使用してください。
```

---

## 🎓 5. まとめ & 成果物作成

### 5.1 本日のまとめ

- **JavaScriptの基礎**: JavaScriptの構文、変数、関数、オブジェクトを理解できる
- **DOMの理解**: DOMの構造、要素の取得、操作を理解できる
- **DOM操作の実践**: JavaScriptを使ってDOM要素を操作できる
- **テスト設計への活用**: JavaScriptとDOM操作の知識を、テスト設計に活用できる

### 5.2 成果物の作成

本日の成果物を作成します。

#### 成果物1: JavaScript基礎の理解レポート

- JavaScriptの基本構文（変数、関数、オブジェクト）
- 主要な概念（非同期処理、配列操作、イベント処理）
- テスト設計への示唆

#### 成果物2: DOM操作コード例

- 要素の取得方法
- 要素の操作方法（内容、属性、スタイルの変更）
- 動的要素の生成と追加
- イベント処理の実装例
- テスト自動化での活用例

### 5.3 次回（Day 15）への準備

次回は、CSS Selectorの理解とWebページ分析を学習します。

**予習課題**:
- 本日作成したJavaScript基礎の理解レポートとDOM操作コード例を確認しておく
- CSS Selectorの基礎を調べておく（可能であれば）

---

## 📋 成果物チェックリスト

本日の終了時点で、以下が完了していることを確認してください：

- [ ] JavaScriptの基本的な構文と概念を理解した
- [ ] DOMの構造と操作を理解した
- [ ] AIにJavaScriptコードを分析させ、構文を理解した
- [ ] AIにDOM操作コードを生成させ、実践的に操作した
- [ ] 実際のWebページでDOM操作を実践した
- [ ] JavaScript基礎の理解レポートを作成した
- [ ] DOM操作コード例を作成した

---

## 📚 参考資料

### 演習用資料
- **演習用/Day14_演習用_サンプルJavaScript.md** - フォーム検証のサンプルスクリプト（演習1「JavaScriptコードの分析」用）。
- **演習用/Day14_演習用_実践演習用サンプル.md** - セクション4用。演習4「動的要素の分析」で貼り付けるJavaScriptのコピー用。
- **演習用/Day14_演習用_実践演習用ページ.html** - セクション4用。ブラウザで開いてステップ1・2・3のDOM操作と演習5の対象にする。

### JavaScript
- [JavaScript基礎](https://developer.mozilla.org/ja/docs/Learn/JavaScript)（MDN Web Docs）
- [JavaScript入門](https://www.javascript.com/learn)（JavaScript公式サイト）
- [JavaScript基礎講座](https://www.google.com/search?q=JavaScript+基礎+講座)（検索結果）

### DOM操作
- [DOM操作の基礎](https://developer.mozilla.org/ja/docs/Web/API/Document_Object_Model)（MDN Web Docs）
- [DOM操作入門](https://www.google.com/search?q=DOM操作+入門)（検索結果）
- [JavaScript DOM操作](https://www.google.com/search?q=JavaScript+DOM操作)（検索結果）

### テスト自動化
- [Playwright公式ドキュメント](https://playwright.dev/)（Playwright公式サイト）
- [Selenium公式ドキュメント](https://www.selenium.dev/)（Selenium公式サイト）

### AI活用
- [AIを活用したコード生成](https://www.google.com/search?q=AI+コード生成)（検索結果）
- [プロンプトエンジニアリング実践](https://www.google.com/search?q=プロンプトエンジニアリング+実践)（検索結果）

---

## ❓ FAQ

### Q1: JavaScriptの知識が全くない場合は？

A: 本日の内容は基礎的な内容なので、AIに説明させながら学習できます。不明な点があれば、AIに質問してください。

### Q2: DOM操作がうまくいかない場合は？

A: 開発者ツールのConsoleでエラーメッセージを確認してください。また、AIに「このDOM操作コードのエラーを修正してください」と質問することもできます。

### Q3: テスト自動化でDOM操作が必要な場合は？

A: PlaywrightやSeleniumなどのテスト自動化ツールは、DOM操作を自動化してくれます。ただし、DOMの構造を理解していると、より効果的なテストを書けます。

---

**最終更新**: 2026年1月
