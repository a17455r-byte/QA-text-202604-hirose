# Day 26: クール2 - Postman操作とAPIテストコード作成

## 📋 概要

本日は、**従来 Day 26（Postman 基本操作）と Day 27（API テストコード作成）を統合した 1 日分**として、Postman の環境構築から基本リクエスト、環境変数、コレクション整理、Pre-request / Tests スクリプト、AI を活用したテストコード生成・改善、データ駆動テストまでを一気通貫で扱います。

### Day 26〜28 で使う API（叩き先）について

クール2の画面アプリ（例：従業員管理の改修版など）に **公開 Web API がほぼない**場合でも、Day 26〜28 の Postman 演習は成立します。次のいずれかを **講師が事前に指定**してください。

1. **研修用 REST API**：メインリポジトリに少数のエンドポイントを用意する、または別リポジトリのサンプル API
2. **公開デモ API**：**基本演習の既定は [JSONPlaceholder](https://jsonplaceholder.typicode.com/)**（[ガイド](https://jsonplaceholder.typicode.com/guide.html)）。ほかに [ReqRes](https://reqres.in/)、[Swagger Petstore](https://petstore.swagger.io/) なども使える（研修のネットワークポリシーに合うものを選ぶ）
3. **契約ファースト**：OpenAPI または Postman Mock を先に定義し、**モック URL** に対してコレクションを組む

**Day 25**（影響範囲・リグレッション）は **メインアプリの改修**を軸にできます。Postman の学習は **HTTP・認証・環境変数・コレクション・テストスクリプト・Runner** の習得が中心なので、叩き先は画面アプリ本体と同一である必要はありません。

本テキスト**第1部の URL 例**は JSONPlaceholder に合わせています。環境変数 `base_url` には `https://jsonplaceholder.typicode.com`（**末尾スラッシュなし**）を設定すると、`{{base_url}}/users` 形式と一致します。

**所要時間**: 1日（約8時間）  
**AI使用時間目標**: 5時間以上（基本の説明取得とテストコード生成・改善の両方を含む）  
**成果物**: Postman環境構築完了、基本操作レポート、Postmanコレクション、APIテストコード（AI生成 + 改善版）

---

## 🎯 学習目標

本日の学習を通じて、以下のことができるようになります：

- ✅ **Postmanの環境構築**: Postmanをインストールし、セットアップできる
- ✅ **基本操作**: GET、POST、PUT、DELETE などのリクエストを送信できる
- ✅ **環境変数**: 環境変数を設定し、リクエストで活用できる
- ✅ **コレクション**: コレクションにリクエストを整理し、管理できる
- ✅ **テストスクリプト**: Pre-request Script、Tests スクリプトを記述できる
- ✅ **AI活用**: Postman の使い方の説明取得と、API テストコードの生成・改善に AI を使える
- ✅ **データ駆動テスト**: Collection Runner と CSV 等でデータ駆動テストを実装できる

---

## 📚 本日の流れ

| フェーズ | 内容 |
| :--- | :--- |
| **1. Postmanの環境構築** | インストール、ワークスペース・コレクション・環境の作成 |
| **2. AIにPostmanの使い方を説明させる** | AIを活用した Postman の全体像・主要機能の把握 |
| **3. 基本的なリクエスト送信** | GET、POST、PUT、DELETE |
| **4. 環境変数の設定** | 環境の切り替え、`{{base_url}}` などの活用 |
| **5. コレクション整理とテストスクリプト** | リクエストの整理、Pre-request / Tests の記述 |
| **6. AIによるテストコード生成・改善とデータ駆動** | プロンプトで生成→評価→改善、Runner + CSV |
| **7. まとめ & 成果物作成** | 振り返り、レポート・コレクションの最終確認 |

---

## 📝 1. Postmanの環境構築

### 1.1 Postmanとは？

Postmanは、APIテストを行うためのツールです。

#### Postmanの特徴

- **GUI操作**: 直感的なGUIでAPIテストを実行
- **コレクション管理**: テストケースをコレクションとして管理
- **環境変数**: 環境変数を使って、異なる環境でテストを実行
- **テストスクリプト**: JavaScriptでテストスクリプトを記述

### 1.2 Postmanのインストール

1. **Postmanのダウンロード**: [Postman公式サイト](https://www.postman.com/downloads/)からダウンロード
2. **インストール**: ダウンロードしたファイルを実行し、インストール
3. **アカウント作成**: Postmanアカウントを作成（オプション、推奨）

### 1.3 Postmanのセットアップ

- **ワークスペースの作成**: テスト用のワークスペースを作成
- **コレクションの作成**: 本日通して使うコレクションを 1 つ作成（午後の演習でリクエストを追加していく）
- **環境の作成**: 少なくとも 1 環境（例：開発用）を作成

---

## 🤖 2. AIにPostmanの使い方を説明させる

### 2.1 演習：Postmanの使い方の説明

**プロンプト例**:
```
あなたは経験豊富なQAエンジニアです。
Postmanの基本的な使い方を、QAエンジニア初心者にもわかりやすく説明してください。

説明観点：
1. Postmanとは何か（APIテストツールとしての役割）
2. 基本的な使い方（リクエストの送信方法）
3. コレクションの作成と管理
4. 環境変数の設定と活用
5. テストスクリプトの記述方法（Pre-request / Tests）
6. APIテストでの活用方法

出力形式：Markdown形式で、各観点ごとに見出しと箇条書きを使用してください
```

### 2.2 主要機能の確認

- **リクエスト送信**: GET、POST、PUT、DELETEなどのHTTPメソッド
- **レスポンス確認**: ステータスコード、ヘッダー、ボディ
- **コレクション・環境・テストスクリプト**: 午後のパートで実装する前提として位置づけを理解する

---

## 📡 3. 基本的なリクエスト送信

### 3.1 GETリクエストの送信

#### GETリクエストの例（JSONPlaceholder）

```
GET https://jsonplaceholder.typicode.com/users
```

（1件取得の例：`GET https://jsonplaceholder.typicode.com/users/1`）

#### 演習：GETリクエスト

1. 新しいリクエストを作成し、GET を選択して URL を入力し Send
2. レスポンスの内容を確認

### 3.2 POSTリクエストの送信

#### POSTリクエストの例（JSONPlaceholder）

```
POST https://jsonplaceholder.typicode.com/users
Content-Type: application/json

{
  "name": "山田太郎",
  "username": "yamada",
  "email": "yamada@example.com"
}
```

JSONPlaceholder は **実データを保存しません**が、**201** と擬似 ID を返すため、成功体験・ボディ検証には十分です。

### 3.3 PUT/DELETEリクエストの送信

#### PUTの例

```
PUT https://jsonplaceholder.typicode.com/users/1
Content-Type: application/json

{
  "id": 1,
  "name": "山田花子",
  "username": "yamadah",
  "email": "yamada-hanako@example.com"
}
```

#### DELETEの例

```
DELETE https://jsonplaceholder.typicode.com/users/1
```

---

## 🔧 4. 環境変数の設定

### 4.1 環境変数とは？

異なる環境（開発、ステージングなど）で URL やトークンを切り替えるための変数です。

### 4.2 設定と活用

1. **Environments** で環境を作成し、`base_url` 等を登録
2. リクエスト URL を `GET {{base_url}}/users` の形式に書き換え

JSONPlaceholder は **認証不要**のため、`Authorization` は不要です。講師指定の API でトークンが必要な場合のみ例として追加します。

```
Authorization: Bearer {{api_key}}
```

#### 演習：環境変数

- 開発用とステージング用の 2 環境を用意し、`base_url` を切り替えて同じリクエストを実行する

---

## 📜 5. コレクション整理とテストスクリプト

午前に作成したリクエストをコレクションに整理し、検証をコード化します。

### 5.1 コレクションにリクエストをまとめる

1. コレクション内で「Add Request」、または既存リクエストを保存
2. フォルダで GET / POST 等に分類すると後の Runner が扱いやすい

### 5.2 Pre-request Script

リクエスト送信**前**に実行されます。

#### 例

```javascript
// 環境変数の設定
pm.environment.set("timestamp", Date.now());

// 認証が必要な API のみ（JSONPlaceholder では不要のため省略してよい）
// const token = pm.environment.get("api_key");
// pm.request.headers.add({
//     key: "Authorization",
//     value: `Bearer ${token}`
// });
```

### 5.3 Tests スクリプト

レスポンス受信**後**に実行されます。

#### 例

```javascript
// ステータスコードの検証
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

// レスポンス時間の検証
pm.test("Response time is less than 500ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(500);
});

// レスポンスボディの検証
pm.test("Response body contains user data", function () {
    const jsonData = pm.response.json();
    pm.expect(jsonData).to.have.property("id");
    pm.expect(jsonData).to.have.property("name");
});

// 環境変数への保存
const jsonData = pm.response.json();
pm.environment.set("user_id", jsonData.id);
```

---

## 🤖 6. AIによるテストコード生成・改善とデータ駆動

**API のエンドポイント**は、**本日の概要**に記載のとおり講師指定（研修用 API・公開デモ API・Postman Mock 等）を用いてください。

**既定の公開デモ**として **JSONPlaceholder** を使う場合：**ベース URL** `https://jsonplaceholder.typicode.com`、**概要** [jsonplaceholder.typicode.com/guide.html](https://jsonplaceholder.typicode.com/guide.html)、**例** `GET/POST /users` ・ `GET /users/1` ・ `GET /posts` など。

### 6.1 演習：APIテストコードの生成

**プロンプト例**:
```
あなたは経験豊富なQAエンジニアです。
以下のAPI仕様に基づいて、Postmanのテストコードを生成してください。

[API仕様を貼り付け]
（JSONPlaceholder を使う場合の例：上記に https://jsonplaceholder.typicode.com/guide.html の要点、または「ベースURL https://jsonplaceholder.typicode.com 、リソース /users /posts 等、認証なし」と記載）
[テストケースを貼り付け]

テストコードの要件：
1. Pre-request Script（環境変数の設定、認証トークンの取得など）
2. Testsスクリプト（ステータスコード、レスポンス時間、レスポンスボディの検証）
3. 環境変数の使用
4. エラーハンドリング

出力形式：JavaScriptコードで、Pre-request ScriptとTestsスクリプトを含めてください
```

#### `[テストケースを貼り付け]` には何を書くか（JSONPlaceholder の場合）

ここには **「どのリクエストを、どう検証したいか」** を、文章や箇条書きで書きます。Day 20〜21 のような正式なテストケース表である必要はありません。

- **書く内容の例**: メソッドとパス（または `{{base_url}}/users` のような形）、期待するステータスコード、レスポンスボディで確認したい項目（配列か、特定のキーがあるか、値の例など）
- **JSONPlaceholder の注意**: 実データは保存されないため、「POST した内容が一覧に永続化されている」などの検証は書かないでください。

**貼り付け用の例（そのままプロンプトにコピーしてよい）**:

```
対象: JSONPlaceholder（base_url は環境変数）

1. GET /users … 200、レスポンスは配列、要素に id / name / username / email があること
2. GET /users/1 … 200、JSON の id が 1 であること
3. POST /users … Body に name, username, email を含む。201、レスポンスに id が含まれること（擬似IDでよい）
4. （任意）GET /posts/1 … 200、userId と title が存在すること
```

時間が限られる場合は、上記のうち **1〜2 項目だけ**に絞って貼っても構いません。

### 6.2 評価観点と改善

**評価観点**: 網羅性、具体性、実行可能性、保守性

**改善プロンプト例**:
```
以下のPostmanテストコードを改善してください。

[生成されたテストコードを貼り付け]
[評価結果を貼り付け]

改善観点：
1. 網羅性の向上（不足しているテストの追加）
2. 具体性の向上（テストコードの具体化）
3. 実行可能性の向上（実行可能な形への修正）
4. 保守性の向上（保守しやすい形への改善）

出力形式：JavaScriptコードで、改善されたPre-request ScriptとTestsスクリプトを含めてください
```

#### `[評価結果を貼り付け]` の意味

ここに入れるのは、**あなた（受講者）や、別のプロンプトで AI に出させた「評価のメモ」**です。例：「ステータスしか見ていない」「レスポンス時間の閾値がない」「環境変数がハードコードされている」など、上記 **評価観点**に沿った指摘の箇条書きです。

- **2段階の意図**: いったん生成コードを人間の目で（または「このコードを評価観点でレビューして」と AI に）整理したうえで、その結果を貼ると、改善プロンプトが **何を直すべきか** はっきりします。
- **`[評価結果を貼り付け]` が空でもよい場合**: 改善プロンプト内で **AI に評価から任せる**ように書けば、1 回で評価＋改善をしてもらえます（下記ワンショット例）。

**ワンショット例（評価と改善を一度に依頼）**:
```
以下のPostmanテストコードについて、次を順に実施してください。

1. 評価観点（網羅性・具体性・実行可能性・保守性）に照らし、問題点・不足を箇条書きで簡潔に述べる
2. その内容を踏まえ、改善したPre-request ScriptとTestsスクリプトだけをJavaScriptコードで出力する

[生成されたテストコードを貼り付け]
```

生成結果をコレクションの該当リクエストに貼り付け、Send / Runner で動作確認します。

### 6.3 データ駆動テスト（Collection Runner）

#### CSV の例（`GET /users/:id` を繰り返し実行する想定）

```csv
user_id,expected_status
1,200
2,200
5,200
```

`user_id` をパス（例：`{{base_url}}/users/{{user_id}}`）に渡し、`expected_status` で `pm.response.to.have.status(...)` を検証します。

#### データ駆動のプロンプト例

```
以下のAPIに対して、データ駆動テストを実装してください。

[API仕様を貼り付け]
（JSONPlaceholder の例：GET https://jsonplaceholder.typicode.com/users/{{user_id}} と CSV の user_id 列を対応させる）
[テストデータを貼り付け]

実装要件：
1. CSVファイルの作成（テストデータ）
2. Pre-request Script（必要に応じて）
3. Testsスクリプト（データに基づいた検証）
4. Collection Runnerでの実行方法

出力形式：Markdown形式で、CSVファイルの例、Pre-request Script、Testsスクリプトを含めてください
```

---

## 🎓 7. まとめ & 成果物作成

### 7.1 本日のまとめ

- Postman の環境構築と基本リクエスト（GET/POST/PUT/DELETE）
- 環境変数とコレクションによる整理
- Pre-request / Tests と AI による生成・改善
- データ駆動テスト（Runner）

### 7.2 成果物

#### 成果物1: Postman環境・基本操作レポート

- インストール確認、ワークスペース・コレクション・環境
- 各メソッドの送信手順と環境変数の使い方

#### 成果物2: PostmanコレクションとAPIテストコード（AI生成 + 改善版）

- コレクション構成、リクエスト一覧、テストスクリプト
- AI 生成版と改善版、改善内容の簡単な説明

### 7.3 次回（Day 27）への準備

次回は、**本日作成したコレクションとテストコードを実行し、結果を評価**します（Collection Runner の再実行、レポート、モック・CI/CD の基礎など）。

**予習課題**:
- コレクションとテストスクリプトを見直しておく
- モックサーバーについて調べておく（可能であれば）

---

## 📋 成果物チェックリスト

- [ ] Postmanをインストールし、ワークスペース・コレクション・環境を用意した
- [ ] AIにPostmanの使い方を説明させた
- [ ] GET、POST、PUT、DELETE を送信した
- [ ] 環境変数（`base_url` 等）を設定し、リクエストで使った
- [ ] Pre-request Script と Tests スクリプトを記述した
- [ ] AIにAPIテストコードを生成させ、改善した
- [ ] データ駆動テスト（CSV + Runner）を実装した
- [ ] 基本操作レポートとコレクション（AI生成 + 改善版）を揃えた

---

## 📚 参考資料

### Postman
- [Postman公式ドキュメント](https://learning.postman.com/docs/)（Postman公式サイト）
- [Postmanテストスクリプト](https://learning.postman.com/docs/writing-scripts/test-scripts/)（Postman公式サイト）

### APIテスト
- [APIテストの基礎](https://www.google.com/search?q=APIテスト+基礎)（検索結果）
- [REST APIテスト](https://www.google.com/search?q=REST+API+テスト)（検索結果）

### AI活用
- [AIを活用したAPIテスト](https://www.google.com/search?q=AI+APIテスト)（検索結果）
- [プロンプトエンジニアリング実践](https://www.google.com/search?q=プロンプトエンジニアリング+実践)（検索結果）

---

## ❓ FAQ

### Q1: Postmanがインストールできない場合は？

A: システム要件を確認してください。また、AIに「Postmanのインストール方法を説明してください」と質問することもできます。

### Q2: リクエストが失敗する場合は？

A: URL、HTTPメソッド、リクエストボディ、ヘッダーを確認してください。また、AIに「このAPIリクエストの問題点を指摘してください」と質問することもできます。

### Q3: 環境変数が正しく動作しない場合は？

A: 変数名・値・選択中の環境を確認してください。

### Q4: 1日で終わらない場合は？

A: 優先順位は「環境構築 → 基本 HTTP → 環境変数 → Tests の 1 本 → AI 生成 1 本 → Runner」の順を推奨します。データ駆動は省略し、Day 27 の実行パートで補完しても構いません。

### Q5: 研修のメインアプリに API がほとんどありません

A: 上記「Day 26〜28 で使う API（叩き先）について」のとおり、**講師指定の別 API（デモ API・研修用 API・モック）**で Postman の操作を学んで問題ありません。メインアプリは Day 25 や Day 29 の E2E などで扱います。

---

**最終更新**: 2026年3月
