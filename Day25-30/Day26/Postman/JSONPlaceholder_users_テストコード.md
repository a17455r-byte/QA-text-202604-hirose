# JSONPlaceholder `/users` — Postman テストコード

QA演習用。API仕様は [JSONPlaceholder Guide](https://jsonplaceholder.typicode.com/guide.html) に基づく。

| 項目 | 値 |
| :--- | :--- |
| ベース URL | `https://jsonplaceholder.typicode.com`（末尾スラッシュなし） |
| リソース | `/users` |
| 認証 | 不要 |

## 環境変数（Postman Environment に事前登録）

| 変数名 | 例 | 説明 |
| :--- | :--- | :--- |
| `base_url` | `https://jsonplaceholder.typicode.com` | ベース URL |
| `user_id` | `1` | GET 単体・Runner 用（任意） |
| `max_response_time_ms` | `3000` | レスポンス時間の上限（任意。未設定時は 3000） |
| `api_key` | （空で可） | 認証が必要な API 用のプレースホルダ（JSONPlaceholder では未使用） |

リクエスト URL の例：

- 一覧: `{{base_url}}/users`
- 単体: `{{base_url}}/users/{{user_id}}`

---

## 1. GET `{{base_url}}/users`（ユーザー一覧）

### Pre-request Script

```javascript
/**
 * GET /users 用 Pre-request Script
 * - 環境変数のデフォルト設定
 * - base_url の存在チェック（エラーハンドリング）
 * - 認証が必要な API 向けのヘッダー付与パターン（JSONPlaceholder では通常不要）
 */

const DEFAULT_BASE_URL = "https://jsonplaceholder.typicode.com";

// base_url が未設定ならデフォルトをセット
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", DEFAULT_BASE_URL);
}

const baseUrl = pm.environment.get("base_url");
if (!baseUrl || typeof baseUrl !== "string") {
    throw new Error("環境変数 base_url が不正です。Environment を選択し、base_url を設定してください。");
}

// リクエスト追跡用タイムスタンプ
pm.environment.set("request_sent_at", Date.now().toString());

// レスポンス時間の閾値（未設定時 3000ms）
if (!pm.environment.get("max_response_time_ms")) {
    pm.environment.set("max_response_time_ms", "3000");
}

// --- 認証トークン（JSONPlaceholder では不要。他 API 用のパターン）---
const apiKey = pm.environment.get("api_key");
if (apiKey) {
    pm.request.headers.upsert({
        key: "Authorization",
        value: `Bearer ${apiKey}`
    });
} else {
    // api_key が空のときは Authorization を付けない（JSONPlaceholder 想定）
    pm.request.headers.remove("Authorization");
}
```

### Tests スクリプト

```javascript
/**
 * GET /users 用 Tests
 * - ステータスコード・レスポンス時間
 * - ボディ構造の検証
 * - 環境変数への保存
 * - エラーハンドリング
 */

const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "3000", 10);

// --- エラーハンドリング: レスポンス未取得 ---
pm.test("[前提] レスポンスが返却されている", function () {
    pm.expect(pm.response, "ネットワークエラーまたはタイムアウトの可能性があります").to.exist;
});

if (!pm.response) {
    console.error("pm.response が存在しません。URL・ネットワーク・Proxy を確認してください。");
    return;
}

// --- ステータスコード ---
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

// --- レスポンス時間 ---
pm.test(`Response time is less than ${maxMs}ms`, function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});

// --- Content-Type ---
pm.test("Content-Type is application/json", function () {
    pm.expect(pm.response.headers.get("Content-Type")).to.include("application/json");
});

// --- ボディ検証（JSON パース失敗時はここで止める）---
let jsonData;
try {
    jsonData = pm.response.json();
} catch (e) {
    pm.test("[エラー] レスポンスボディを JSON として解析できる", function () {
        pm.expect.fail(`JSON の解析に失敗しました: ${e.message}`);
    });
    return;
}

pm.test("Response body is a non-empty array", function () {
    pm.expect(jsonData).to.be.an("array").that.is.not.empty;
});

pm.test("Each user has required fields (id, name, username, email)", function () {
    jsonData.forEach(function (user, index) {
        pm.expect(user, `index ${index}`).to.have.property("id");
        pm.expect(user, `index ${index}`).to.have.property("name");
        pm.expect(user, `index ${index}`).to.have.property("username");
        pm.expect(user, `index ${index}`).to.have.property("email");
    });
});

// 先頭ユーザーの id を環境変数に保存（後続リクエスト GET /users/{{user_id}} などで利用）
if (Array.isArray(jsonData) && jsonData.length > 0 && jsonData[0].id != null) {
    pm.environment.set("user_id", String(jsonData[0].id));
    pm.environment.set("last_user_name", jsonData[0].name || "");
}

pm.test("[保存] user_id が環境変数に設定された", function () {
    const savedId = pm.environment.get("user_id");
    pm.expect(savedId, "user_id が保存されていません").to.exist.and.not.equal("");
});
```

---

## 2. GET `{{base_url}}/users/{{user_id}}`（ユーザー1件）

事前に上記 GET `/users` を実行するか、Environment に `user_id` = `1` を設定してください。

### Pre-request Script

```javascript
const DEFAULT_BASE_URL = "https://jsonplaceholder.typicode.com";

if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", DEFAULT_BASE_URL);
}

// user_id が未設定なら 1 を使用
if (!pm.environment.get("user_id")) {
    pm.environment.set("user_id", "1");
}

const userId = pm.environment.get("user_id");
if (!/^\d+$/.test(String(userId))) {
    throw new Error(`user_id が不正です: ${userId}（数値を指定してください）`);
}

pm.environment.set("request_sent_at", Date.now().toString());

const apiKey = pm.environment.get("api_key");
if (apiKey) {
    pm.request.headers.upsert({
        key: "Authorization",
        value: `Bearer ${apiKey}`
    });
}
```

### Tests スクリプト

```javascript
const expectedUserId = parseInt(pm.environment.get("user_id") || "1", 10);
const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "3000", 10);

pm.test("[前提] レスポンスが返却されている", function () {
    pm.expect(pm.response).to.exist;
});

if (!pm.response) {
    return;
}

pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

pm.test(`Response time is less than ${maxMs}ms`, function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});

let jsonData;
try {
    jsonData = pm.response.json();
} catch (e) {
    pm.test("[エラー] レスポンスボディを JSON として解析できる", function () {
        pm.expect.fail(`JSON の解析に失敗しました: ${e.message}`);
    });
    return;
}

pm.test("Response is a single user object (not array)", function () {
    pm.expect(jsonData).to.be.an("object");
    pm.expect(jsonData).to.not.be.an("array");
});

pm.test(`User id is ${expectedUserId}`, function () {
    pm.expect(jsonData.id).to.eql(expectedUserId);
});

pm.test("User has name, username, email", function () {
    pm.expect(jsonData).to.have.property("name");
    pm.expect(jsonData).to.have.property("username");
    pm.expect(jsonData).to.have.property("email");
});

pm.environment.set("last_user_name", jsonData.name || "");
```

---

## 3. POST `{{base_url}}/users`（ユーザー作成・擬似）

JSONPlaceholder は **実データを永続化しません**。201 と擬似 ID が返ることのみ検証します。

**Body（raw / JSON）の例:**

```json
{
  "name": "山田太郎",
  "username": "yamada_taro",
  "email": "yamada@example.com"
}
```

### Pre-request Script

```javascript
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", "https://jsonplaceholder.typicode.com");
}

// POST 用ボディ（環境変数から組み立てる例）
const postName = pm.environment.get("post_user_name") || "QA Test User";
const postUsername = pm.environment.get("post_user_username") || "qa_test_user";
const postEmail = pm.environment.get("post_user_email") || "qa.test@example.com";

const requestBody = {
    name: postName,
    username: postUsername,
    email: postEmail
};

pm.environment.set("last_post_body", JSON.stringify(requestBody));
pm.request.headers.upsert({ key: "Content-Type", value: "application/json" });
pm.request.body.update({
    mode: "raw",
    raw: JSON.stringify(requestBody)
});

pm.environment.set("request_sent_at", Date.now().toString());
```

### Tests スクリプト

```javascript
const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "3000", 10);

pm.test("[前提] レスポンスが返却されている", function () {
    pm.expect(pm.response).to.exist;
});

if (!pm.response) {
    return;
}

pm.test("Status code is 201 Created", function () {
    pm.response.to.have.status(201);
});

pm.test(`Response time is less than ${maxMs}ms`, function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});

let jsonData;
try {
    jsonData = pm.response.json();
} catch (e) {
    pm.test("[エラー] レスポンスボディを JSON として解析できる", function () {
        pm.expect.fail(`JSON の解析に失敗しました: ${e.message}`);
    });
    return;
}

pm.test("Response contains id (pseudo ID from JSONPlaceholder)", function () {
    pm.expect(jsonData).to.have.property("id");
    pm.expect(jsonData.id).to.be.a("number");
});

pm.test("Response echoes posted name and email", function () {
    const sentBody = pm.environment.get("last_post_body");
    if (sentBody) {
        const sent = JSON.parse(sentBody);
        pm.expect(jsonData.name).to.eql(sent.name);
        pm.expect(jsonData.email).to.eql(sent.email);
    } else {
        pm.expect(jsonData).to.have.property("name");
        pm.expect(jsonData).to.have.property("email");
    }
});

// 作成された擬似 ID を保存（後続テストで参照可能）
if (jsonData.id != null) {
    pm.environment.set("created_user_id", String(jsonData.id));
}
```

---

## Postman への貼り付け手順

1. Environment を作成し、`base_url` = `https://jsonplaceholder.typicode.com` を登録する
2. コレクションにリクエストを 3 件追加する（GET 一覧 / GET 単体 / POST）
3. 各リクエストの **Pre-request Script** / **Tests** に、上記の対応するコードブロックをコピーする
4. 右上で Environment を選択してから **Send** する
5. **Test Results** タブで合格数を確認する

## 注意（JSONPlaceholder の仕様）

- POST / PUT / DELETE は成功レスポンスを返すが、**サーバー上のデータは更新されない**
- 「POST 後に GET 一覧で追加データが見える」ことは検証しない
- 認証・レート制限はないため、`api_key` は演習用の拡張パターンとしてのみ記載している

## Collection Runner（任意）

`GET /users/{{user_id}}` を CSV で回す例（`users_runner.csv`）:

```csv
user_id,expected_status
1,200
2,200
5,200
```

Tests 内で `pm.iterationData.get("expected_status")` を使う場合は、次を追加する:

```javascript
const expectedStatus = parseInt(pm.iterationData.get("expected_status") || "200", 10);
pm.test(`Status code is ${expectedStatus}`, function () {
    pm.response.to.have.status(expectedStatus);
});
```
