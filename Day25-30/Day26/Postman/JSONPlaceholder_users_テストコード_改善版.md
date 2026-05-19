# JSONPlaceholder `/users` — Postman テストコード（改善版）

元ファイル: [JSONPlaceholder_users_テストコード.md](./JSONPlaceholder_users_テストコード.md)

---

## 変更点サマリー

| 観点 | 主な改善内容 |
| :--- | :--- |
| **1. 網羅性** | 一覧件数（10件）・ID一意・`address`/`company` ネスト・メール形式・404 異常系・PUT/DELETE の追加 |
| **2. 具体性** | `user_id=1` 時の期待値（名前・メール）を明示検証。Runner 用 `expected_status` 対応 |
| **3. 実行可能性** | 共通ライブラリ `globalThis.qaLib` で重複削減。JSON パース・前提チェックを共通化。Postman 標準 API のみ使用 |
| **4. 保守性** | 設定値を `CONFIG` に集約。テスト名に `[GET一覧]` 等のプレフィックス。コレクションに1回だけ貼る共通スクリプト |

### 元版からの主な差分（コード）

| # | 変更 | 理由 |
| :---: | :--- | :--- |
| A | **コレクション共通 `qaLib`** を新設 | Pre-request / Tests の重複ロジックを1か所に集約 |
| B | GET 一覧で **件数=10**・**ID重複なし** を検証 | JSONPlaceholder の固定データに合わせた具体検証 |
| C | GET 一覧で **`address` / `company` のネスト** を検証 | 網羅性（必須4項目だけ→実レスポンス構造に近づける） |
| D | GET 単体で **id=1 の name / email を固定値比較** | 具体性の向上 |
| E | GET 単体で **`phone` / `website` / `address.geo`** を検証 | 不足フィールドの追加 |
| F | POST で **`username` のエコー**・`id >= 1` を検証 | 送信項目の網羅 |
| G | **GET `/users/999`（404）** リクエストを追加 | 異常系・エラーハンドリング |
| H | **PUT / DELETE** の最小テストを追加 | CRUD 演習の網羅（永続化は検証しない） |
| I | Runner 時 **`pm.iterationData`** で期待ステータス切替 | データ駆動テストを Tests 内に統合 |
| J | `pm.request.headers.remove` を廃止 | 一部 Postman バージョンで不安定なため `upsert` のみに統一 |

---

## 環境変数

| 変数名 | 例 | 説明 |
| :--- | :--- | :--- |
| `base_url` | `https://jsonplaceholder.typicode.com` | ベース URL（末尾スラッシュなし） |
| `user_id` | `1` | GET 単体・PUT・DELETE 用 |
| `max_response_time_ms` | `3000` | レスポンス時間上限 |
| `expected_user_count` | `10` | GET 一覧の期待件数 |
| `api_key` | （空） | 任意。設定時のみ Authorization 付与 |
| `post_user_name` | `QA Test User` | POST Body 用（任意） |
| `post_user_username` | `qa_test_user` | 同上 |
| `post_user_email` | `qa.test@example.com` | 同上 |

**Collection Runner 用 CSV 例**（`GET /users/{{user_id}}`）:

```csv
user_id,expected_status,expected_name
1,200,Leanne Graham
2,200,
999,404,
```

---

## 0. コレクション共通スクリプト（1回だけ貼る）

対象: **コレクション** → **Pre-request Script**（全リクエストの前に実行）

```javascript
/**
 * qaLib — コレクション共通ユーティリティ（改善版）
 * 各リクエストの Tests から globalThis.qaLib で参照する
 */
(function initQaLib() {
    const DEFAULT_BASE_URL = "https://jsonplaceholder.typicode.com";

    const CONFIG = {
        defaultBaseUrl: DEFAULT_BASE_URL,
        defaultMaxResponseTimeMs: 3000,
        defaultExpectedUserCount: 10,
        emailPattern: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
        userRequiredFields: ["id", "name", "username", "email"],
        userNestedFields: {
            address: ["street", "city", "zipcode"],
            geo: ["lat", "lng"],
            company: ["name"]
        },
        user1Expected: {
            id: 1,
            name: "Leanne Graham",
            email: "Sincere@april.biz",
            username: "Bret"
        }
    };

    function getEnv(key, fallback) {
        const v = pm.environment.get(key);
        if (v === undefined || v === null || v === "") {
            return fallback;
        }
        return v;
    }

    function getConfig() {
        return {
            baseUrl: getEnv("base_url", CONFIG.defaultBaseUrl),
            maxResponseTimeMs: parseInt(getEnv("max_response_time_ms", String(CONFIG.defaultMaxResponseTimeMs)), 10),
            expectedUserCount: parseInt(getEnv("expected_user_count", String(CONFIG.defaultExpectedUserCount)), 10),
            userId: getEnv("user_id", "1"),
            apiKey: getEnv("api_key", "")
        };
    }

    function ensureEnvironmentDefaults() {
        const cfg = getConfig();
        if (!pm.environment.get("base_url")) {
            pm.environment.set("base_url", CONFIG.defaultBaseUrl);
        }
        if (!pm.environment.get("max_response_time_ms")) {
            pm.environment.set("max_response_time_ms", String(CONFIG.defaultMaxResponseTimeMs));
        }
        if (!pm.environment.get("expected_user_count")) {
            pm.environment.set("expected_user_count", String(CONFIG.defaultExpectedUserCount));
        }
        pm.environment.set("request_sent_at", String(Date.now()));
        return cfg;
    }

    function validateBaseUrl(baseUrl) {
        if (!baseUrl || typeof baseUrl !== "string") {
            throw new Error("[qaLib] base_url が不正です。Environment を選択してください。");
        }
        if (baseUrl.endsWith("/")) {
            throw new Error("[qaLib] base_url の末尾にスラッシュを付けないでください。");
        }
    }

    function applyAuthHeader(apiKey) {
        if (apiKey) {
            pm.request.headers.upsert({
                key: "Authorization",
                value: "Bearer " + apiKey
            });
        }
    }

    function validateUserId(userId) {
        if (!/^\d+$/.test(String(userId))) {
            throw new Error("[qaLib] user_id が不正です: " + userId + "（正の整数を指定）");
        }
    }

    function assertResponseExists(testPrefix) {
        pm.test(testPrefix + " [前提] レスポンスが返却されている", function () {
            pm.expect(pm.response, "ネットワークエラーまたはタイムアウト").to.exist;
        });
        return Boolean(pm.response);
    }

    function parseJsonBody(testPrefix) {
        if (!pm.response) {
            return { ok: false, data: null, error: "no response" };
        }
        try {
            return { ok: true, data: pm.response.json(), error: null };
        } catch (e) {
            pm.test(testPrefix + " [エラー] JSON として解析できる", function () {
                pm.expect.fail("JSON parse error: " + e.message);
            });
            return { ok: false, data: null, error: e.message };
        }
    }

    function assertStatus(testPrefix, expectedStatus) {
        pm.test(testPrefix + " Status code is " + expectedStatus, function () {
            pm.response.to.have.status(expectedStatus);
        });
    }

    function assertResponseTime(testPrefix, maxMs) {
        pm.test(testPrefix + " Response time < " + maxMs + "ms", function () {
            pm.expect(pm.response.responseTime).to.be.below(maxMs);
        });
    }

    function assertJsonContentType(testPrefix) {
        pm.test(testPrefix + " Content-Type includes application/json", function () {
            const ct = pm.response.headers.get("Content-Type") || "";
            pm.expect(ct).to.include("application/json");
        });
    }

    function validateUserCore(user, label) {
        CONFIG.userRequiredFields.forEach(function (field) {
            pm.expect(user, label).to.have.property(field);
        });
        pm.expect(user.id, label + " id").to.be.a("number");
        pm.expect(user.email, label + " email").to.match(CONFIG.emailPattern);
    }

    function validateUserNested(user, label) {
        pm.expect(user, label).to.have.property("address");
        CONFIG.userNestedFields.address.forEach(function (f) {
            pm.expect(user.address, label + ".address").to.have.property(f);
        });
        pm.expect(user.address, label + ".address").to.have.property("geo");
        CONFIG.userNestedFields.geo.forEach(function (f) {
            pm.expect(user.address.geo, label + ".address.geo").to.have.property(f);
        });
        pm.expect(user, label).to.have.property("company");
        CONFIG.userNestedFields.company.forEach(function (f) {
            pm.expect(user.company, label + ".company").to.have.property(f);
        });
    }

    function getIterationExpectedStatus(fallback) {
        const fromCsv = pm.iterationData ? pm.iterationData.get("expected_status") : null;
        if (fromCsv !== undefined && fromCsv !== null && fromCsv !== "") {
            return parseInt(fromCsv, 10);
        }
        return fallback;
    }

    globalThis.qaLib = {
        CONFIG: CONFIG,
        getConfig: getConfig,
        ensureEnvironmentDefaults: ensureEnvironmentDefaults,
        validateBaseUrl: validateBaseUrl,
        applyAuthHeader: applyAuthHeader,
        validateUserId: validateUserId,
        assertResponseExists: assertResponseExists,
        parseJsonBody: parseJsonBody,
        assertStatus: assertStatus,
        assertResponseTime: assertResponseTime,
        assertJsonContentType: assertJsonContentType,
        validateUserCore: validateUserCore,
        validateUserNested: validateUserNested,
        getIterationExpectedStatus: getIterationExpectedStatus
    };
})();
```

---

## 1. GET `{{base_url}}/users`（ユーザー一覧）

**Pre-request Script**

```javascript
// 【改善】共通 qaLib を利用（コレクション Pre-request に qaLib を貼っていること）
const lib = globalThis.qaLib;
if (!lib) {
    throw new Error("コレクションの Pre-request Script に qaLib を貼ってください。");
}

const cfg = lib.ensureEnvironmentDefaults();
lib.validateBaseUrl(cfg.baseUrl);
lib.applyAuthHeader(cfg.apiKey);
```

**Tests スクリプト**

```javascript
const lib = globalThis.qaLib;
const PREFIX = "[GET一覧]";
const cfg = lib.getConfig();
const maxMs = cfg.maxResponseTimeMs;
const expectedCount = cfg.expectedUserCount;

if (!lib.assertResponseExists(PREFIX)) {
    return;
}

lib.assertStatus(PREFIX, 200);
lib.assertResponseTime(PREFIX, maxMs);
lib.assertJsonContentType(PREFIX);

const parsed = lib.parseJsonBody(PREFIX);
if (!parsed.ok) {
    return;
}
const users = parsed.data;

pm.test(PREFIX + " レスポンスは非空の配列", function () {
    pm.expect(users).to.be.an("array").that.is.not.empty;
});

// 【改善 B】件数の具体検証
pm.test(PREFIX + " ユーザー件数が " + expectedCount + " 件", function () {
    pm.expect(users).to.have.lengthOf(expectedCount);
});

// 【改善 B】ID の一意性
pm.test(PREFIX + " 全 user.id が一意", function () {
    const ids = users.map(function (u) { return u.id; });
    const unique = new Set(ids);
    pm.expect(unique.size).to.eql(ids.length);
});

pm.test(PREFIX + " 各ユーザーに必須フィールドとメール形式", function () {
    users.forEach(function (user, index) {
        lib.validateUserCore(user, "index " + index);
    });
});

// 【改善 C】ネスト構造
pm.test(PREFIX + " 各ユーザーに address / company が存在", function () {
    users.forEach(function (user, index) {
        lib.validateUserNested(user, "index " + index);
    });
});

// 【改善】先頭ユーザーが id=1（JSONPlaceholder 固定データ）
pm.test(PREFIX + " 先頭ユーザーの id は 1", function () {
    pm.expect(users[0].id).to.eql(1);
});

if (users[0] && users[0].id != null) {
    pm.environment.set("user_id", String(users[0].id));
    pm.environment.set("last_user_name", users[0].name || "");
}

pm.test(PREFIX + " [保存] user_id が環境変数に設定された", function () {
    pm.expect(pm.environment.get("user_id")).to.exist.and.not.equal("");
});
```

---

## 2. GET `{{base_url}}/users/{{user_id}}`（ユーザー1件）

**Pre-request Script**

```javascript
const lib = globalThis.qaLib;
if (!lib) {
    throw new Error("コレクションの Pre-request Script に qaLib を貼ってください。");
}

const cfg = lib.ensureEnvironmentDefaults();
lib.validateBaseUrl(cfg.baseUrl);

if (!pm.environment.get("user_id")) {
    pm.environment.set("user_id", "1");
}
lib.validateUserId(pm.environment.get("user_id"));
lib.applyAuthHeader(cfg.apiKey);
```

**Tests スクリプト**

```javascript
const lib = globalThis.qaLib;
const PREFIX = "[GET単体]";
const cfg = lib.getConfig();
const expectedUserId = parseInt(cfg.userId, 10);
const maxMs = cfg.maxResponseTimeMs;

// 【改善 I】Runner CSV の expected_status を優先（通常は 200）
const expectedStatus = lib.getIterationExpectedStatus(200);
const expectedNameFromCsv = pm.iterationData ? pm.iterationData.get("expected_name") : null;

if (!lib.assertResponseExists(PREFIX)) {
    return;
}

lib.assertStatus(PREFIX, expectedStatus);
lib.assertResponseTime(PREFIX, maxMs);

if (expectedStatus !== 200) {
  // 【改善 G】404 等の異常系ではボディ検証をスキップ
  pm.test(PREFIX + " 異常系のため詳細ボディ検証をスキップ", function () {
    pm.expect(expectedStatus).to.be.oneOf([404, 400, 500]);
  });
  return;
}

lib.assertJsonContentType(PREFIX);

const parsed = lib.parseJsonBody(PREFIX);
if (!parsed.ok) {
    return;
}
const user = parsed.data;

pm.test(PREFIX + " 単体オブジェクト（配列ではない）", function () {
    pm.expect(user).to.be.an("object");
    pm.expect(user).to.not.be.an("array");
});

pm.test(PREFIX + " id が " + expectedUserId, function () {
    pm.expect(user.id).to.eql(expectedUserId);
});

lib.validateUserCore(user, "user");
lib.validateUserNested(user, "user");

// 【改善 D/E】具体値・追加フィールド
pm.test(PREFIX + " phone / website が存在", function () {
    pm.expect(user).to.have.property("phone").that.is.a("string").and.not.empty;
    pm.expect(user).to.have.property("website").that.is.a("string").and.not.empty;
});

if (expectedUserId === 1) {
    pm.test(PREFIX + " id=1 の name / email / username（固定値）", function () {
        const exp = lib.CONFIG.user1Expected;
        pm.expect(user.name).to.eql(exp.name);
        pm.expect(user.email).to.eql(exp.email);
        pm.expect(user.username).to.eql(exp.username);
    });
}

// 【改善 I】CSV で expected_name が指定されていれば検証
if (expectedNameFromCsv) {
    pm.test(PREFIX + " name が CSV 期待値と一致", function () {
        pm.expect(user.name).to.eql(expectedNameFromCsv);
    });
}

pm.environment.set("last_user_name", user.name || "");
```

---

## 3. POST `{{base_url}}/users`（作成・擬似）

**Pre-request Script**

```javascript
const lib = globalThis.qaLib;
if (!lib) {
    throw new Error("コレクションの Pre-request Script に qaLib を貼ってください。");
}

lib.ensureEnvironmentDefaults();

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

**Tests スクリプト**

```javascript
const lib = globalThis.qaLib;
const PREFIX = "[POST]";
const maxMs = lib.getConfig().maxResponseTimeMs;

if (!lib.assertResponseExists(PREFIX)) {
    return;
}

lib.assertStatus(PREFIX, 201);
lib.assertResponseTime(PREFIX, maxMs);
lib.assertJsonContentType(PREFIX);

const parsed = lib.parseJsonBody(PREFIX);
if (!parsed.ok) {
    return;
}
const body = parsed.data;
let sent = {};

try {
    sent = JSON.parse(pm.environment.get("last_post_body") || "{}");
} catch (e) {
    pm.test(PREFIX + " [エラー] last_post_body を解析できる", function () {
        pm.expect.fail(e.message);
    });
    return;
}

// 【改善 F】送信項目のエコー・id の妥当性
pm.test(PREFIX + " 擬似 id が正の数", function () {
    pm.expect(body).to.have.property("id");
    pm.expect(body.id).to.be.a("number").that.is.at.least(1);
});

pm.test(PREFIX + " 送信した name / username / email がエコーされる", function () {
    pm.expect(body.name).to.eql(sent.name);
    pm.expect(body.username).to.eql(sent.username);
    pm.expect(body.email).to.eql(sent.email);
    pm.expect(body.email).to.match(lib.CONFIG.emailPattern);
});

if (body.id != null) {
    pm.environment.set("created_user_id", String(body.id));
}
```

---

## 4. GET `{{base_url}}/users/999`（異常系・404）【改善 G 新規】

URL は固定で `999`（存在しない ID）。Environment の `user_id` は使わない。

**Pre-request Script**

```javascript
const lib = globalThis.qaLib;
if (!lib) {
    throw new Error("コレクションの Pre-request Script に qaLib を貼ってください。");
}
lib.ensureEnvironmentDefaults();
lib.validateBaseUrl(lib.getConfig().baseUrl);
```

**Tests スクリプト**

```javascript
const lib = globalThis.qaLib;
const PREFIX = "[GET異常404]";

if (!lib.assertResponseExists(PREFIX)) {
    return;
}

lib.assertStatus(PREFIX, 404);
lib.assertResponseTime(PREFIX, lib.getConfig().maxResponseTimeMs);

pm.test(PREFIX + " 404 時はボディが空オブジェクトまたは最小", function () {
    const parsed = lib.parseJsonBody(PREFIX);
    if (parsed.ok) {
        pm.expect(Object.keys(parsed.data).length).to.be.at.most(0);
    }
});
```

---

## 5. PUT `{{base_url}}/users/{{user_id}}`（更新・擬似）【改善 H 新規】

**Pre-request Script**

```javascript
const lib = globalThis.qaLib;
if (!lib) {
    throw new Error("コレクションの Pre-request Script に qaLib を貼ってください。");
}
lib.ensureEnvironmentDefaults();
lib.validateUserId(pm.environment.get("user_id") || "1");

const requestBody = {
    id: parseInt(pm.environment.get("user_id") || "1", 10),
    name: pm.environment.get("put_user_name") || "Updated QA User",
    username: pm.environment.get("put_user_username") || "updated_qa",
    email: pm.environment.get("put_user_email") || "updated@example.com"
};

pm.environment.set("last_put_body", JSON.stringify(requestBody));
pm.request.headers.upsert({ key: "Content-Type", value: "application/json" });
pm.request.body.update({ mode: "raw", raw: JSON.stringify(requestBody) });
```

**Tests スクリプト**

```javascript
const lib = globalThis.qaLib;
const PREFIX = "[PUT]";

if (!lib.assertResponseExists(PREFIX)) {
    return;
}

lib.assertStatus(PREFIX, 200);
lib.assertResponseTime(PREFIX, lib.getConfig().maxResponseTimeMs);

const parsed = lib.parseJsonBody(PREFIX);
if (!parsed.ok) {
    return;
}

const sent = JSON.parse(pm.environment.get("last_put_body") || "{}");

pm.test(PREFIX + " 更新内容がエコーされる（永続化はされない）", function () {
    pm.expect(parsed.data.id).to.eql(sent.id);
    pm.expect(parsed.data.name).to.eql(sent.name);
    pm.expect(parsed.data.email).to.eql(sent.email);
});
```

---

## 6. DELETE `{{base_url}}/users/{{user_id}}`（削除・擬似）【改善 H 新規】

**Pre-request Script**

```javascript
const lib = globalThis.qaLib;
if (!lib) {
    throw new Error("コレクションの Pre-request Script に qaLib を貼ってください。");
}
lib.ensureEnvironmentDefaults();
lib.validateUserId(pm.environment.get("user_id") || "1");
```

**Tests スクリプト**

```javascript
const lib = globalThis.qaLib;
const PREFIX = "[DELETE]";

if (!lib.assertResponseExists(PREFIX)) {
    return;
}

lib.assertStatus(PREFIX, 200);
lib.assertResponseTime(PREFIX, lib.getConfig().maxResponseTimeMs);

pm.test(PREFIX + " DELETE 成功（JSONPlaceholder は実削除しない）", function () {
    pm.expect(pm.response.code).to.eql(200);
});
```

---

## 貼り付け手順（改善版）

1. コレクションの **Pre-request Script** に「**0. コレクション共通スクリプト**」を貼る
2. リクエストを 6 件作成し、各 **Pre-request** / **Tests** に上記をコピーする
3. Environment に `base_url` を設定し、**Send** で動作確認する
4. `GET /users` → `GET /users/{{user_id}}` の順で実行すると `user_id` が自動連携される

## 注意

- JSONPlaceholder は POST / PUT / DELETE 後も **GET 一覧の件数は変わらない**
- `GET /users/999` は現行 API で **404**（仕様変更時は `expected_status` を見直す）
