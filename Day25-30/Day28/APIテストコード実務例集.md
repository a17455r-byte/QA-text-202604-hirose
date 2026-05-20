# API テストコード 実務例集（Postman）

Postman の **Pre-request Script** / **Tests** を、実務でそのまま流用・改変できる形でまとめたサンプル集です。  
例の叩き先は [JSONPlaceholder](https://jsonplaceholder.typicode.com/) を想定しています（認証不要）。

---

## 使用プロンプト（作成依頼文）

```
実務でよく使うAPIテストコードの例をまとめた資料を作成してください。

要件：
1. Pre-request Scriptの例（環境変数設定、認証トークン取得など）
2. Testsスクリプトの例（ステータスコード検証、レスポンス検証など）
3. データ駆動テストの例
4. エラーハンドリングの例

出力形式：Markdown形式で、各例ごとにコードと説明を含めてください
専門用語は最後に表形式で解説してください

上記のプロンプトを冒頭に記載してください
保存先はさきほどと同じです
```

**関連資料:** [Postman_実務操作ガイド.md](./Postman_実務操作ガイド.md)、[../Day26/Postman/JSONPlaceholder_users_テストコード_改善版.md](../Day26/Postman/JSONPlaceholder_users_テストコード_改善版.md)

---

## 使い方

| 項目 | 内容 |
|:---|:---|
| 貼り付け先 | 各リクエストの **Pre-request Script** / **Tests** タブ |
| 共通変数 | Environment に `base_url`, `max_response_time_ms` 等を定義 |
| プレフィックス | `[GET一覧]` 等を付けると Runner 結果が読みやすい |

---

## 1. Pre-request Script の例

### 例 1-1. 環境変数のデフォルト設定

**用途:** `base_url` 未設定時のフォールバック、実行トレース用タイムスタンプ。

**説明:** チームメンバーが Environment を選び忘れても、デモ API で最低限動くようにします。`request_sent_at` はログ・デバッグ用です。

```javascript
const DEFAULT_BASE_URL = "https://jsonplaceholder.typicode.com";

if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", DEFAULT_BASE_URL);
}

if (!pm.environment.get("max_response_time_ms")) {
    pm.environment.set("max_response_time_ms", "3000");
}

const baseUrl = pm.environment.get("base_url");
if (!baseUrl || baseUrl.endsWith("/")) {
    throw new Error("base_url が不正です。末尾スラッシュなしで設定してください。");
}

pm.environment.set("request_sent_at", String(Date.now()));
```

---

### 例 1-2. Bearer トークン（認証ヘッダー）の付与

**用途:** `api_key` または `access_token` が Environment にある API。

**説明:** トークンがあるときだけ `Authorization` を付与します。JSONPlaceholder では通常不要ですが、実 API では定番パターンです。

```javascript
const token = pm.environment.get("access_token") || pm.environment.get("api_key");

if (token) {
    pm.request.headers.upsert({
        key: "Authorization",
        value: "Bearer " + token
    });
}
// トークンが無い場合はヘッダーを付けない（公開 API 想定）
```

---

### 例 1-3. ログインしてトークンを取得（チェーンの前置）

**用途:** 別リクエスト「POST /login」の **Tests** で token を保存し、以降の Pre-request で参照する前提の **受け側** 例。

**説明:** ログインリクエスト自体の Pre-request は空でもよい。ログイン **Tests** で `pm.environment.set("access_token", json.token)` した後、本スクリプトが有効になります。

```javascript
// トークン期限切れの簡易チェック（任意）
const expiresAt = pm.environment.get("token_expires_at");
if (expiresAt && Date.now() > parseInt(expiresAt, 10)) {
    console.warn("access_token の期限が切れている可能性があります。ログインを再実行してください。");
}

const token = pm.environment.get("access_token");
if (!token) {
    throw new Error("access_token がありません。先にログインリクエストを実行してください。");
}

pm.request.headers.upsert({
    key: "Authorization",
    value: "Bearer " + token
});
```

**ログイン Tests 側（参考）:**

```javascript
if (pm.response.code === 200) {
    const json = pm.response.json();
    pm.environment.set("access_token", json.token);
    pm.environment.set("token_expires_at", String(Date.now() + 3600000)); // 1時間後（例）
}
```

---

### 例 1-4. POST 用 Body の組み立て

**用途:** POST / PUT で送信 JSON を Environment から生成。

**説明:** Body を Pre-request で組み立てると、Tests で「送信内容との一致」を検証しやすくなります。

```javascript
const requestBody = {
    name: pm.environment.get("post_user_name") || "QA Test User",
    username: pm.environment.get("post_user_username") || "qa_test_user",
    email: pm.environment.get("post_user_email") || "qa.test@example.com"
};

pm.environment.set("last_post_body", JSON.stringify(requestBody));
pm.request.headers.upsert({ key: "Content-Type", value: "application/json" });
pm.request.body.update({
    mode: "raw",
    raw: JSON.stringify(requestBody, null, 2)
});
```

---

### 例 1-5. パスパラメータ用 ID の検証と設定

**用途:** `GET {{base_url}}/users/{{user_id}}` の前処理。

**説明:** 不正な `user_id` を Pre-request で弾くと、Tests まで行かず原因が明確になります。

```javascript
const userId = pm.environment.get("user_id") || "1";

if (!/^\d+$/.test(String(userId))) {
    throw new Error("user_id が不正です: " + userId);
}

pm.environment.set("user_id", String(userId));
```

---

## 2. Tests スクリプトの例

### 例 2-1. ステータスコードとレスポンス時間

**用途:** すべての API で入れておきたい最小セット。

**説明:** `max_response_time_ms` は Environment で環境ごとに調整できます。

```javascript
const PREFIX = "[API]";
const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "3000", 10);

pm.test(PREFIX + " Status code is 200", function () {
    pm.response.to.have.status(200);
});

pm.test(PREFIX + " Response time < " + maxMs + "ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});
```

**201 を期待する POST の例:**

```javascript
pm.test("Status code is 201 Created", function () {
    pm.response.to.have.status(201);
});
```

---

### 例 2-2. Content-Type と JSON 解析

**用途:** JSON API の標準チェック。

**説明:** 解析に失敗したら以降のボディ検証をスキップするパターンは「4. エラーハンドリング」に示します。

```javascript
pm.test("Content-Type includes application/json", function () {
    const ct = pm.response.headers.get("Content-Type") || "";
    pm.expect(ct).to.include("application/json");
});

let jsonData;
try {
    jsonData = pm.response.json();
} catch (e) {
    pm.test("Response body is valid JSON", function () {
        pm.expect.fail("JSON parse error: " + e.message);
    });
    return;
}
```

---

### 例 2-3. 配列レスポンスの検証（GET 一覧）

**対象 URL 例:** `GET {{base_url}}/users`

**説明:** 一覧 API でよく使うパターンです。JSONPlaceholder は 10 件固定です。

```javascript
let users;
try {
    users = pm.response.json();
} catch (e) {
    pm.test("JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

pm.test("Response is non-empty array", function () {
    pm.expect(users).to.be.an("array").that.is.not.empty;
});

pm.test("Each user has id, name, username, email", function () {
    users.forEach(function (user, index) {
        pm.expect(user, "index " + index).to.have.property("id");
        pm.expect(user, "index " + index).to.have.property("name");
        pm.expect(user, "index " + index).to.have.property("username");
        pm.expect(user, "index " + index).to.have.property("email");
    });
});

// 後続リクエスト用に先頭 ID を保存
if (users[0] && users[0].id != null) {
    pm.environment.set("user_id", String(users[0].id));
}
```

---

### 例 2-4. 単体オブジェクトの検証（GET 1 件）

**対象 URL 例:** `GET {{base_url}}/users/1`

```javascript
const expectedId = parseInt(pm.environment.get("user_id") || "1", 10);
let user;
try {
    user = pm.response.json();
} catch (e) {
    pm.test("JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

pm.test("Response is object (not array)", function () {
    pm.expect(user).to.be.an("object");
    pm.expect(user).to.not.be.an("array");
});

pm.test("User id matches " + expectedId, function () {
    pm.expect(user.id).to.eql(expectedId);
});

pm.test("Email format", function () {
    pm.expect(user.email).to.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/);
});
```

---

### 例 2-5. POST レスポンスのエコー検証

**説明:** 送信 Body を Environment に保存している前提（例 1-4）。

```javascript
let body;
try {
    body = pm.response.json();
} catch (e) {
    pm.test("JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

const sent = JSON.parse(pm.environment.get("last_post_body") || "{}");

pm.test("Response echoes posted name and email", function () {
    pm.expect(body.name).to.eql(sent.name);
    pm.expect(body.email).to.eql(sent.email);
});

pm.test("Response has pseudo id", function () {
    pm.expect(body.id).to.be.a("number").that.is.at.least(1);
});

pm.environment.set("created_user_id", String(body.id));
```

---

## 3. データ駆動テストの例

### 3-1. CSV ファイル

**ファイル名例:** `users_data_driven.csv`

```csv
user_id,expected_status,expected_name
1,200,Leanne Graham
2,200,
5,200,
999,404,
```

| 列 | 意味 |
|:---|:---|
| `user_id` | パス `/users/{id}` に渡す値 |
| `expected_status` | 期待 HTTP ステータス |
| `expected_name` | 200 時のみ名前を検証（空ならスキップ） |

**Runner 設定:** Data に CSV を選択、Iterations = データ行数（4）。

---

### 3-2. Pre-request（CSV 連携）

**対象 URL:** `GET {{base_url}}/users/{{user_id}}`

**説明:** `pm.iterationData` は **Collection Runner + CSV** のときだけ値があります。単体 Send 時は Environment にフォールバックします。

```javascript
const DEFAULT_BASE_URL = "https://jsonplaceholder.typicode.com";
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", DEFAULT_BASE_URL);
}

const userIdFromCsv = pm.iterationData.get("user_id");
const userId = userIdFromCsv || pm.environment.get("user_id") || "1";

if (!/^\d+$/.test(String(userId))) {
    throw new Error("user_id が不正: " + userId);
}

pm.environment.set("user_id", String(userId));

const expectedStatus = pm.iterationData.get("expected_status");
if (expectedStatus !== undefined && expectedStatus !== null && expectedStatus !== "") {
    pm.environment.set("dd_expected_status", String(expectedStatus));
}

const expectedName = pm.iterationData.get("expected_name");
if (expectedName) {
    pm.environment.set("dd_expected_name", String(expectedName));
} else {
    pm.environment.unset("dd_expected_name");
}

console.log("[DD] iteration=" + pm.info.iteration + ", user_id=" + userId);
```

---

### 3-3. Tests（CSV の expected_status に連動）

```javascript
const PREFIX = "[DD GET /users/{{user_id}}]";
const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "3000", 10);

const expectedStatus = parseInt(
    pm.iterationData.get("expected_status")
    || pm.environment.get("dd_expected_status")
    || "200",
    10
);
const expectedUserId = parseInt(pm.environment.get("user_id") || "1", 10);
const expectedName = pm.iterationData.get("expected_name") || pm.environment.get("dd_expected_name");

pm.test(PREFIX + " Status is " + expectedStatus, function () {
    pm.response.to.have.status(expectedStatus);
});

pm.test(PREFIX + " Response time OK", function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});

if (expectedStatus !== 200) {
    return; // 404 等はボディ詳細検証をスキップ
}

let user;
try {
    user = pm.response.json();
} catch (e) {
    pm.test("JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

pm.test(PREFIX + " id matches user_id", function () {
    pm.expect(user.id).to.eql(expectedUserId);
});

if (expectedName) {
    pm.test(PREFIX + " name matches CSV", function () {
        pm.expect(user.name).to.eql(expectedName);
    });
}
```

---

### 3-4. CSV なし（スクリプト内配列）

**用途:** パターンが少ないとき、CSV ファイルを増やしたくないとき。

**Pre-request:**

```javascript
const testData = [
    { user_id: "1", expected_status: "200" },
    { user_id: "2", expected_status: "200" },
    { user_id: "999", expected_status: "404" }
];

const row = testData[pm.info.iteration];
if (!row) {
    throw new Error("testData に iteration " + pm.info.iteration + " がありません。Iterations を " + testData.length + " にしてください。");
}

pm.environment.set("user_id", row.user_id);
pm.environment.set("dd_expected_status", row.expected_status);
```

**Runner:** Data は使わず、**Iterations = testData.length（3）**。

**Tests:** `dd_expected_status` を参照（例 3-3 と同様）。

---

## 4. エラーハンドリングの例

### 例 4-1. レスポンス未取得（ネットワークエラー）

**説明:** `pm.response` が無い場合、以降の `pm.response.json()` は落ちます。先に存在チェックします。

```javascript
pm.test("[前提] Response exists", function () {
    pm.expect(pm.response, "ネットワークエラーまたはタイムアウトの可能性").to.exist;
});

if (!pm.response) {
    console.error("pm.response がありません。URL・Proxy・VPN を確認してください。");
    return;
}

// 以降、通常の Tests を続ける
```

---

### 例 4-2. JSON パース失敗時に以降をスキップ

```javascript
let jsonData;
try {
    jsonData = pm.response.json();
} catch (e) {
    pm.test("[エラー] Valid JSON", function () {
        pm.expect.fail("JSON の解析に失敗: " + e.message + "\nBody: " + pm.response.text().substring(0, 200));
    });
    return;
}

// jsonData を使った検証を続ける
```

---

### 例 4-3. ステータス別の分岐（正常 / 異常）

**用途:** 200 のときだけ Body を詳細検証、404 のときはステータスのみ。

```javascript
const expectedStatus = parseInt(pm.environment.get("dd_expected_status") || "200", 10);

pm.test("Status is " + expectedStatus, function () {
    pm.response.to.have.status(expectedStatus);
});

if (expectedStatus !== 200) {
    pm.test("Skip body validation for error status", function () {
        pm.expect(expectedStatus).to.be.oneOf([400, 401, 403, 404, 500]);
    });
    return;
}

// 200 のときのみ以下を実行
const json = pm.response.json();
pm.test("Has id", function () {
    pm.expect(json).to.have.property("id");
});
```

---

### 例 4-4. Pre-request での入力バリデーション（早期失敗）

**説明:** 不正な入力で API を叩かず、Runner 上で原因を明確にします。

```javascript
const userId = pm.environment.get("user_id");
if (!userId || !/^\d+$/.test(String(userId))) {
    throw new Error("[Pre-request] user_id が未設定または不正: " + userId);
}
```

---

### 例 4-5. 配列・オブジェクトの安全な参照

**説明:** ネストされた JSON で `undefined` 参照による Script Error を防ぎます。

```javascript
let json;
try {
    json = pm.response.json();
} catch (e) {
    pm.test("JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

pm.test("address.geo.lat exists", function () {
    pm.expect(json).to.have.property("address");
    pm.expect(json.address).to.have.property("geo");
    pm.expect(json.address.geo).to.have.property("lat");
});
```

---

### 例 4-6. 失敗時のデバッグログ

```javascript
if (pm.response.code !== 200) {
    console.log("Unexpected status:", pm.response.code);
    console.log("Body:", pm.response.text());
}
```

---

## 5. 組み合わせ例（実務テンプレート）

**GET 一覧（最小テンプレート）**

| タブ | やること |
|:---|:---|
| Pre-request | 例 1-1（base_url デフォルト） |
| Tests | 例 4-1 → 例 2-1 → 例 2-2 → 例 2-3 |

**認証付き GET**

| タブ | やること |
|:---|:---|
| Pre-request | 例 1-1 + 例 1-3 |
| Tests | 例 4-1 → 例 2-1 → 例 2-4 |

**データ駆動**

| タブ | やること |
|:---|:---|
| Pre-request | 例 3-2 |
| Tests | 例 4-1 → 例 3-3 |

---

## 専門用語解説

| 用語 | 読み方 | 意味 |
|:---|:---|:---|
| **Pre-request Script** | プリリクエスト | リクエスト送信前に実行する JavaScript |
| **Tests** | テスト | レスポンス受信後に実行する検証スクリプト |
| **pm.test** | — | 1 件のアサーションを登録する関数 |
| **pm.expect** | — | Chai 形式の期待値アサーション |
| **pm.environment** | — | Environment 変数の get / set / unset |
| **pm.iterationData** | — | Collection Runner の CSV 1 行分のデータ |
| **pm.info.iteration** | — | Runner 実行時の 0 始まりの回数インデックス |
| **pm.response** | — | 直近レスポンス（code, headers, json(), text()） |
| **アサーション** | — | 期待と実際を比較し Pass/Fail を判定すること |
| **データ駆動テスト** | — | CSV 等で入力・期待値を変えながら同じ Tests を繰り返す手法 |
| **Bearer Token** | ベアラートークン | `Authorization: Bearer <token>` 形式の認証 |
| **エコー** | — | サーバーが送信した値をそのまま返すこと |
| **早期 return** | — | Tests 内で `return` し、以降の検証をスキップすること |
| **throw** | スロー | Pre-request でエラーを出し、リクエスト自体を止めること |
| **upsert** | アップサート | ヘッダーがなければ追加、あれば更新すること |

---

**作成日:** 2026-05-19
