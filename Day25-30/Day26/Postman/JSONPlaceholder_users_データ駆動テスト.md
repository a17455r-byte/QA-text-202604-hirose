# JSONPlaceholder `/users/{{user_id}}` — データ駆動テスト

API仕様: [JSONPlaceholder Guide](https://jsonplaceholder.typicode.com/guide.html)


| 項目      | 値                                      |
| ------- | -------------------------------------- |
| メソッド    | GET                                    |
| URL     | `{{base_url}}/users/{{user_id}}`       |
| ベース URL | `https://jsonplaceholder.typicode.com` |
| 認証      | 不要                                     |


Collection Runner で CSV の各行を1イテレーションとして実行し、`user_id` ごとに API を叩いて `expected_status` を検証します。

---

## 1. CSV ファイル（テストデータ）

### ファイル名

`users_data_driven.csv`（本フォルダに同梱）

### 内容

```csv
user_id,expected_status
1,200
2,200
5,200
```


| 列名                | 説明                      |
| ----------------- | ----------------------- |
| `user_id`         | パス `/users/{id}` に渡す ID |
| `expected_status` | 期待する HTTP ステータスコード      |


### 拡張例（任意）

名前まで CSV で検証したい場合は列を追加できます。

```csv
user_id,expected_status,expected_name
1,200,Leanne Graham
2,200,Ervin Howell
5,200,Chelsey Dietrich
999,404,
```

異常系（404）を回す場合は、Tests スクリプトの「拡張版」を使ってください（後述）。

---

## 2. Postman の準備

### 2.1 Environment


| 変数名                    | 初期値                                    |
| ---------------------- | -------------------------------------- |
| `base_url`             | `https://jsonplaceholder.typicode.com` |
| `max_response_time_ms` | `3000`（任意）                             |


### 2.2 リクエスト設定


| 項目        | 設定値                                  |
| --------- | ------------------------------------ |
| メソッド      | GET                                  |
| URL       | `{{base_url}}/users/{{user_id}}`     |
| リクエスト名（例） | `GET users by user_id (Data Driven)` |


**ポイント:** URL は `{{user_id}}` のままにし、Pre-request Script で CSV の値を環境変数 `user_id` に書き込みます。Runner 1行目ごとに URL が切り替わります。

---

## 3. Pre-request Script

Runner 実行時は `pm.iterationData` から CSV の行データを読み取ります。単体 Send 時は Environment の `user_id` にフォールバックします。

```javascript
/**
 * データ駆動 GET /users/{{user_id}}
 * - Collection Runner: pm.iterationData から CSV 列を取得
 * - 単体 Send: Environment の user_id を使用
 */

const DEFAULT_BASE_URL = "https://jsonplaceholder.typicode.com";

// base_url のデフォルト
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", DEFAULT_BASE_URL);
}

const baseUrl = pm.environment.get("base_url");
if (!baseUrl || baseUrl.endsWith("/")) {
    throw new Error("base_url を確認してください（末尾スラッシュなし）。");
}

// CSV 行 → 環境変数（Runner 時）
const userIdFromCsv = pm.iterationData.get("user_id");
const expectedStatusFromCsv = pm.iterationData.get("expected_status");
const expectedNameFromCsv = pm.iterationData.get("expected_name"); // 拡張 CSV 用（任意）

const userId = userIdFromCsv || pm.environment.get("user_id") || "1";

if (!/^\d+$/.test(String(userId))) {
    throw new Error("user_id が不正です: " + userId);
}

pm.environment.set("user_id", String(userId));

if (expectedStatusFromCsv !== undefined && expectedStatusFromCsv !== null && expectedStatusFromCsv !== "") {
    pm.environment.set("dd_expected_status", String(expectedStatusFromCsv));
}

if (expectedNameFromCsv) {
    pm.environment.set("dd_expected_name", String(expectedNameFromCsv));
} else {
    pm.environment.unset("dd_expected_name");
}

pm.environment.set("dd_iteration", String(pm.info.iteration + 1));
console.log("[Data Driven] iteration=" + pm.info.iteration + ", user_id=" + userId);
```

---

## 4. Tests スクリプト

CSV の `expected_status` に基づいて検証します。200 のときのみ JSON ボディを詳細チェックします。

```javascript
/**
 * データ駆動 Tests — GET /users/{{user_id}}
 */

const PREFIX = "[DD GET /users/{{user_id}}]";
const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "3000", 10);

// 期待値: CSV → 環境変数 → デフォルト 200
const expectedStatus = parseInt(
    pm.iterationData.get("expected_status")
    || pm.environment.get("dd_expected_status")
    || "200",
    10
);
const expectedUserId = parseInt(pm.environment.get("user_id") || "1", 10);
const expectedName = pm.iterationData.get("expected_name") || pm.environment.get("dd_expected_name");

// JSONPlaceholder 固定データ（expected_name 列がない場合の参照用）
const KNOWN_USERS = {
    1: { name: "Leanne Graham", email: "Sincere@april.biz" },
    2: { name: "Ervin Howell", email: "Shanna@melissa.tv" },
    5: { name: "Chelsey Dietrich", email: "Lucio_Hettinger@annie.ca" }
};

pm.test(PREFIX + " レスポンスが返却されている", function () {
    pm.expect(pm.response, "ネットワークエラー").to.exist;
});

if (!pm.response) {
    return;
}

pm.test(PREFIX + " Status code is " + expectedStatus, function () {
    pm.response.to.have.status(expectedStatus);
});

pm.test(PREFIX + " Response time < " + maxMs + "ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});

// 200 以外（404 等）はここで終了
if (expectedStatus !== 200) {
    pm.test(PREFIX + " 異常系: 詳細ボディ検証をスキップ", function () {
        pm.expect(expectedStatus).to.be.oneOf([400, 404, 500]);
    });
    return;
}

pm.test(PREFIX + " Content-Type is application/json", function () {
    pm.expect(pm.response.headers.get("Content-Type")).to.include("application/json");
});

let jsonData;
try {
    jsonData = pm.response.json();
} catch (e) {
    pm.test(PREFIX + " JSON として解析できる", function () {
        pm.expect.fail(e.message);
    });
    return;
}

pm.test(PREFIX + " 単体ユーザーオブジェクト", function () {
    pm.expect(jsonData).to.be.an("object").and.not.an("array");
});

pm.test(PREFIX + " id が CSV の user_id と一致 (" + expectedUserId + ")", function () {
    pm.expect(jsonData.id).to.eql(expectedUserId);
});

pm.test(PREFIX + " 必須フィールド (id, name, username, email)", function () {
    ["id", "name", "username", "email"].forEach(function (key) {
        pm.expect(jsonData).to.have.property(key);
    });
    pm.expect(jsonData.email).to.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/);
});

// CSV に expected_name がある場合はそれを優先
if (expectedName) {
    pm.test(PREFIX + " name が CSV 期待値と一致", function () {
        pm.expect(jsonData.name).to.eql(expectedName);
    });
} else if (KNOWN_USERS[expectedUserId]) {
    pm.test(PREFIX + " name / email が JSONPlaceholder 固定値と一致", function () {
        pm.expect(jsonData.name).to.eql(KNOWN_USERS[expectedUserId].name);
        pm.expect(jsonData.email).to.eql(KNOWN_USERS[expectedUserId].email);
    });
}
```

---

## 5. Collection Runner での実行方法

### 5.1 手順

1. Postman で対象コレクションを開く
2. 右上 **Run**（またはコレクション右クリック → **Run collection**）をクリック
3. **Collection Runner** 画面で次を設定する


| 設定項目                | 値                                             |
| ------------------- | --------------------------------------------- |
| **Select requests** | `GET users by user_id (Data Driven)` のみチェック   |
| **Environment**     | `base_url` を登録した Environment を選択              |
| **Iterations**      | `3`（CSV 行数と同じ。未指定時は CSV 行数に合わせる）              |
| **Delay**           | `0` ms（任意）                                    |
| **Data**            | **Select File** → `users_data_driven.csv` を選択 |


1. **Run JSONPlaceholder ...** をクリック
2. 実行後、各イテレーションの Pass / Fail を確認する

### 5.2 期待される結果


| Iteration | user_id | expected_status | 結果                     |
| --------- | ------- | --------------- | ---------------------- |
| 1         | 1       | 200             | Pass（Leanne Graham）    |
| 2         | 2       | 200             | Pass（Ervin Howell）     |
| 3         | 5       | 200             | Pass（Chelsey Dietrich） |


**Tests passed:** イテレーション数 × テスト数（例: 3 イテレーション × 約 7 テスト = 21 passed）

### 5.3 CSV と Iterations の関係

- **Data に CSV を指定した場合:** 通常は **Iterations = CSV のデータ行数** に自動調整される
- CSV 行数より Iterations が多いと、データ行を使い切った後は空の `pm.iterationData` になる → **Iterations は 3 に合わせる** ことを推奨

### 5.4 トラブルシューティング


| 症状                       | 原因と対処                                                                                  |
| ------------------------ | -------------------------------------------------------------------------------------- |
| 全イテレーションで同じ `user_id`    | Pre-request Script 未設定、または CSV 未選択                                                     |
| `user_id is not defined` | URL が `{{user_id}}` になっているか、Pre-request で `pm.environment.set("user_id", ...)` しているか確認 |
| Status が常に 200 想定で Fail  | CSV の `expected_status` 列名の typo（`expected_status` であること）                              |
| 404 行で Fail              | 拡張 CSV で `999,404` を使う場合、Tests の異常系分岐（`expectedStatus !== 200`）が入っているか確認               |


---

## 6. ファイル一覧（本演習）


| ファイル                                             | 用途                               |
| ------------------------------------------------ | -------------------------------- |
| [users_data_driven.csv](./users_data_driven.csv) | Collection Runner にインポートするテストデータ |
| 本 Markdown                                       | Pre-request / Tests のコピー元、実行手順   |


---

## 7. 注意（JSONPlaceholder の仕様）

- GET `/users/{id}` は固定の 10 ユーザー（id: 1〜10）のみ 200 を返す
- 存在しない id（例: 999）は **404** と空オブジェクト `{}`
- データ駆動で **永続化の検証はしない**（POST 後の GET 一覧件数変更などは対象外）

---

## 8. チェックリスト

- `users_data_driven.csv` を Postman Runner の Data に設定した
- Environment に `base_url` を設定した
- リクエスト URL が `{{base_url}}/users/{{user_id}}` である
- Pre-request Script / Tests を貼り付けた
- Runner で 3 イテレーションすべて Pass した

