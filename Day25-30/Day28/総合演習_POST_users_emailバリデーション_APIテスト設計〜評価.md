# 総合演習：POST /users email バリデーション — API テスト設計〜評価

Day 25〜27 で学んだ流れに沿い、JSONPlaceholder を題材に **仮の改修シナリオ** について API テストを設計・実行・評価するためのまとめです。

---

## 前提

### API（教材既定）

| 項目 | 内容 |
|:---|:---|
| 名称 | [JSONPlaceholder](https://jsonplaceholder.typicode.com/) |
| ベース URL | `https://jsonplaceholder.typicode.com`（`base_url` は **末尾スラッシュなし**） |
| 公式ガイド | https://jsonplaceholder.typicode.com/guide.html |
| 注意 | **実データは永続化されない**（POST 成功後も GET 一覧の件数は変わらない） |

### 今回使うエンドポイント

| メソッド | パス | 実 API の挙動（現状） |
|:---|:---|:---|
| GET | `/users` | 200、ユーザー配列（10 件） |
| GET | `/users/1` | 200、ユーザー 1 件 |
| POST | `/users` | **常に 201**、送信 JSON のエコー + 擬似 `id` |

### 仮の改修シナリオ

> `POST /users` に **email に `@` を含まない場合は 422（Unprocessable Entity）** を返すサーバー側バリデーションが追加されたと**仮定**する。

| 観点 | 内容 |
|:---|:---|
| 本番想定 | `email: "invalid"` → **422**、エラーメッセージ付き |
| 本番想定 | `email: "user@example.com"` → **201** |
| **実 API** | 上記に関わらず **常に 201**（JSONPlaceholder は仕様変更なし） |

**422 の検証方針（本ドキュメント）**

| 方式 | 用途 |
|:---|:---|
| **A. 実 API + Tests** | 正常系（201）のみ自動 Pass。422 はコメント・手動観点として記載 |
| **B. Postman Mock** | 422 Example を返すリクエストを追加し、**本番想定の異常系** を自動検証 |

---

## Day 25〜27 の流れとの対応

```mermaid
flowchart LR
    D25[Day25 計画] --> D26[Day26 構築]
    D26 --> D27[Day27 実行評価]
    D25 --> |影響範囲・リグレ選定| S1[§1-2 本ドキュメント]
    D26 --> |Pre-request Tests| S3[§3 本ドキュメント]
    D27 --> |Runner Mock レポート| S4[§4 本ドキュメント]
```

---

## 1. テスト範囲・影響の整理（Day 25：影響範囲分析に相当）

### 1.1 改修の直接影響

| 対象 | 影響内容 |
|:---|:---|
| **POST /users** | リクエスト Body の `email` 検証が追加。`@` なし → 422 |
| **POST の正常系** | 従来どおり有効な email で 201（仮定） |
| **POST の異常系** | 新規：`email` 欠落・形式不正・`@` なし |

**直接影響外（今回の仮改修では変更なし）**

- GET `/users`、`GET /users/{id}` のレスポンススキーマ
- PUT / DELETE（本演習のスコープ外）
- 認証（JSONPlaceholder は不要）

### 1.2 間接影響

| 観点 | 影響の有無 | 説明 |
|:---|:---:|:---|
| **GET 一覧** | 間接・低 | POST のバリデーション変更は GET の **処理ロジックを直接変更しない**。ただし共通ミドルウェアやルーティング変更があれば理論上は波及しうる → 本仮定では **POST 専用バリデーション** とみなす |
| **GET 1 件** | 間接・低 | 同上 |
| **クライアント（画面）** | 間接・中 | 422 時にエラーメッセージ表示が必要（API テスト外だが E2E で確認候補） |
| **下流バッチ等** | なし | 本 API 範囲外 |

### 1.3 データ影響

- JSONPlaceholder は POST を **DB に保存しない** ため、**データ永続化への影響はなし**。
- 本番 API では「不正 email のユーザーが作成されない」ことの確認が追加される。

### 1.4 UI 影響（参考）

- ユーザー登録フォームで email 入力エラー表示（422 レスポンスの利用）。
- API テスト単体では対象外。Day 25 の **UI 影響** として記録のみ。

### 1.5 API 影響（まとめ）

| 操作 | HTTP | 仮改修後の期待 | 実 API（現状） |
|:---|:---:|:---|:---|
| 一覧取得 | GET /users | 200（変更なし） | 200 |
| 1 件取得 | GET /users/1 | 200（変更なし） | 200 |
| 作成・正常 email | POST /users | **201** | 201 |
| 作成・@ なし email | POST /users | **422** | **201**（※実 API は検証不可） |

### 1.6 テスト範囲（スコープ）の定義

**In（今回の API テストでカバー）**

- POST `/users` 正常系（201、Body エコー）
- POST `/users` 異常系（422、`@` なし email）— **モックまたは設計観点**
- GET `/users`、GET `/users/1` リグレ相当（200、主要フィールド）

**Out**

- 画面 E2E、DB 整合、性能・負荷、他エンドポイント

---

## 2. 確認の優先度・再テスト範囲の選定（Day 25：リグレッション選定に相当）

### 2.1 選定基準の適用

| 基準 | POST 正常/異常 | GET 一覧 | GET 1件 |
|:---|:---|:---|:---|
| **影響範囲** | 大（直接） | 小（間接） | 小（間接） |
| **ビジネス重要度** | 高（作成） | 高（参照） | 中 |
| **過去障害** | 要確認 | 要確認 | 要確認 |
| **既存 TC** | 新規・更新 | 既存流用可 | 既存流用可 |

### 2.2 優先度付きテスト一覧

| 優先度 | ID | リクエスト | 目的 | 実行先 |
|:---:|:---|:---|:---|:---|
| **高** | T-01 | POST /users（有効 email） | 仮改修後も正常作成できること | **実 API** |
| **高** | T-02 | POST /users（email に @ なし） | 422 が返ること（本番想定） | **Mock** または観点のみ |
| **高** | T-03 | POST /users（email 空・欠落） | 422 または 400（契約次第） | **Mock** または観点のみ |
| **中** | T-04 | GET /users | 一覧が壊れていない（リグレ） | **実 API** |
| **中** | T-05 | GET /users/1 | 1 件取得が壊れていない（リグレ） | **実 API** |
| **低** | T-06 | GET /users/999 | 404 異常系（参考） | **実 API** |

### 2.3 リグレッション（GET）の扱い

**なぜ GET も回すか**

- POST 専用バリデーションとはいえ、**共通基盤のデグレ** を疑う場合はスモークとして GET を実行する。
- JSONPlaceholder では POST は永続化しないため、「POST 後に GET で増えているか」は **検証しない**。

**リグレの最小セット（推奨）**

1. GET `/users` … 200、配列、要素に `id` / `email` 等
2. GET `/users/1` … 200、`id === 1`

**Runner での実行順（推奨）**

```
1. GET /users          … リグレ
2. GET /users/1        … リグレ
3. POST /users（正常） … 改修対象・実 API
4. POST /users（@なし）… Mock 環境のみ / 別コレクション
```

### 2.4 選定理由の記録（成果物用）

| ID | 選定理由（要約） |
|:---|:---|
| T-01 | 改修の核心。201 とエコーを確認しないとリリース不可 |
| T-02 | 今回追加されたバリデーションの主異常系。実 API では Mock が必須 |
| T-04, T-05 | 直接影響は小だが、参照系のデグレ防止。コストが低い |

---

## 3. API テストコード作成の要点（Day 26）

### 3.1 コレクション構成（推奨）

```
JSONPlaceholder_総合演習/
├── 01_リグレ_GET/
│   ├── GET_users_一覧
│   └── GET_users_1_単体
├── 02_POST_実API/
│   └── POST_users_正常_email
└── 03_POST_Mock_異常系/          … Environment: base_url = Mock URL
    ├── POST_users_422_email無効
    └── POST_users_422_email欠落
```

### 3.2 Environment 変数

| 変数名 | 実 API 用 | Mock 用 |
|:---|:---|:---|
| `base_url` | `https://jsonplaceholder.typicode.com` | `https://xxxx.mock.pstmn.io` |
| `max_response_time_ms` | `3000` | `3000` |
| `post_user_email` | `qa.valid@example.com` | （正常系では未使用） |
| `post_user_email_invalid` | — | `invalid-email-no-at`（@なし・T-02 用） |
| `test_case` | — | `POST_422_email_no_at` 等（任意・トレース用） |

### 3.3 POST 正常系（実 API）— Pre-request

```javascript
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", "https://jsonplaceholder.typicode.com");
}

const requestBody = {
    name: pm.environment.get("post_user_name") || "QA Test User",
    username: pm.environment.get("post_user_username") || "qa_test_user",
    email: pm.environment.get("post_user_email") || "qa.valid@example.com"
};

pm.environment.set("last_post_body", JSON.stringify(requestBody));
pm.request.headers.upsert({ key: "Content-Type", value: "application/json" });
pm.request.body.update({ mode: "raw", raw: JSON.stringify(requestBody) });
```

### 3.4 POST 正常系（実 API）— Tests

```javascript
const PREFIX = "[POST 正常]";

pm.test(PREFIX + " Status is 201", function () {
    pm.response.to.have.status(201);
});

let body;
try {
    body = pm.response.json();
} catch (e) {
    pm.test(PREFIX + " JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

const sent = JSON.parse(pm.environment.get("last_post_body") || "{}");

pm.test(PREFIX + " Echoes email with @", function () {
    pm.expect(sent.email).to.match(/@/);
    pm.expect(body.email).to.eql(sent.email);
});

pm.test(PREFIX + " Has pseudo id", function () {
    pm.expect(body.id).to.be.a("number");
});

// 本番想定メモ: email に @ が無い場合は 422（実 API では未検証）
```

### 3.5 POST 異常系 — Pre-request

異常系も正常系と同様に **Pre-request で Body を組み立て** ます。Mock Run では `base_url` を Mock URL に切り替えてください。

**実 API に Send した場合:** 現状は **201** が返るため、§3.6 の Tests（422 期待）は Fail します。異常系の自動 Pass は **Mock 環境** で実行します。

#### 3.5.1 T-02: email に `@` なし（`POST_users_422_email無効`）

```javascript
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", "https://jsonplaceholder.typicode.com");
}

// 本番想定: @ を含まない email → 422
const requestBody = {
    name: pm.environment.get("post_user_name") || "QA Invalid User",
    username: pm.environment.get("post_user_username") || "qa_invalid",
    email: pm.environment.get("post_user_email_invalid") || "invalid-email-no-at"
};

pm.environment.set("last_post_body", JSON.stringify(requestBody));
pm.environment.set("test_case", "POST_422_email_no_at");

pm.request.headers.upsert({ key: "Content-Type", value: "application/json" });
pm.request.body.update({
    mode: "raw",
    raw: JSON.stringify(requestBody, null, 2)
});

console.log("[Pre-request 異常] email without @:", requestBody.email);
```

#### 3.5.2 T-03: email フィールド欠落（`POST_users_422_email欠落`）

```javascript
if (!pm.environment.get("base_url")) {
    pm.environment.set("base_url", "https://jsonplaceholder.typicode.com");
}

// 本番想定: email フィールドなし → 422 または 400（契約次第）
const requestBody = {
    name: pm.environment.get("post_user_name") || "QA No Email User",
    username: pm.environment.get("post_user_username") || "qa_no_email"
    // email を意図的に省略
};

pm.environment.set("last_post_body", JSON.stringify(requestBody));
pm.environment.set("test_case", "POST_422_email_missing");

pm.request.headers.upsert({ key: "Content-Type", value: "application/json" });
pm.request.body.update({
    mode: "raw",
    raw: JSON.stringify(requestBody, null, 2)
});

console.log("[Pre-request 異常] body without email field");
```

### 3.6 POST 異常系（本番想定 422）— Mock 用 Tests

**前提:** 各リクエストに、§3.5 で送る Body に対応する Example を **Status 422** で登録済み（§4.5 参照）。

#### 3.6.1 T-02: `@` なし email — Tests

```javascript
const PREFIX = "[POST 異常 @なし]";

pm.test(PREFIX + " Status is 422 (production assumption)", function () {
    pm.response.to.have.status(422);
});

// 送信 Body の確認（Pre-request で組み立てた内容）
pm.test(PREFIX + " Request had email without @", function () {
    const sent = JSON.parse(pm.environment.get("last_post_body") || "{}");
    pm.expect(sent.email).to.exist;
    pm.expect(sent.email).to.not.include("@");
});

let json;
try {
    json = pm.response.json();
} catch (e) {
    pm.test(PREFIX + " JSON parse", function () { pm.expect.fail(e.message); });
    return;
}

// エラーボディの契約例（プロジェクトで定義されたら追加）
pm.test(PREFIX + " Error body structure", function () {
    // 例: pm.expect(json).to.have.property("message");
    pm.expect(json).to.be.an("object");
});
```

#### 3.6.2 T-03: email 欠落 — Tests

```javascript
const PREFIX = "[POST 異常 email欠落]";

pm.test(PREFIX + " Status is 422 or 400", function () {
    pm.expect(pm.response.code).to.be.oneOf([400, 422]);
});

pm.test(PREFIX + " Request body had no email field", function () {
    const sent = JSON.parse(pm.environment.get("last_post_body") || "{}");
    pm.expect(sent).to.not.have.property("email");
});
```

**実 API に同じ Body を送った場合の Tests（参考・ドキュメント用）**

```javascript
// 実 API 実行時: 現状は 201 になるため、上記 422 Tests は Fail する。
// コレクションを Mock 用フォルダに分けるか、Environment で切り替える。
pm.test("[参考] 実APIでは201のまま（仮改修未反映）", function () {
    if (pm.environment.get("target") === "real_api") {
        pm.expect(pm.response.code).to.eql(201);
    }
});
```

### 3.7 GET リグレ — Tests（抜粋）

```javascript
pm.test("[GET 一覧] Status 200", function () {
    pm.response.to.have.status(200);
});

const users = pm.response.json();
pm.test("[GET 一覧] Non-empty array", function () {
    pm.expect(users).to.be.an("array").that.is.not.empty;
});
```

### 3.8 本番想定のみのテスト観点（自動化しない場合）

実 API のみで演習するとき、次を **テスト設計書・チェックリスト** に残す。

| # | 観点 | 期待 | 実 API での確認 |
|:---:|:---|:---|:---|
| 1 | email `user@example.com` | 201 | 自動（T-01） |
| 2 | email `noatsign` | 422 | **手動/Mock** |
| 3 | email 空文字 | 422 または 400 | **手動/Mock** |
| 4 | email フィールド欠落 | 422 または 400 | **手動/Mock** |
| 5 | 422 時 Body にエラー理由 | 仕様どおり | **Mock** |

---

## 4. テスト実行と評価の観点（Day 27）

### 4.1 実行パターンの切り分け

| パターン | Environment | 対象リクエスト | 目的 |
|:---|:---|:---|:---|
| **スモーク（実 API）** | `JSONPlaceholder_実API` | GET 一覧・1件、POST 正常 | 日常確認・CI |
| **異常系（Mock）** | `JSONPlaceholder_Mock` | POST 422 系 | 本番想定の異常系自動化 |
| **フル回帰** | 実 API | 上記すべて（POST 異常は Skip または別 Run） | リリース前 |

### 4.2 Collection Runner 設定

**実 API 用 Run**

| 設定 | 値 |
|:---|:---|
| Environment | `JSONPlaceholder_実API` |
| 選択リクエスト | `01_リグレ_GET/*`, `02_POST_実API/*` |
| Iterations | 1 |
| Data | なし |

**Mock 用 Run**

| 設定 | 値 |
|:---|:---|
| Environment | `JSONPlaceholder_Mock`（`base_url` = Mock URL） |
| 選択リクエスト | `03_POST_Mock_異常系/*` |
| Iterations | 1 |

### 4.3 評価観点

| 観点 | 確認内容 | 合格の目安 |
|:---|:---|:---|
| **成功率** | Pass / Fail 数 | 実 API Run: POST 正常 + GET が Pass |
| **失敗原因** | 422 を実 API で期待していないか | POST 異常を Mock Run に分離していれば実 API は Pass |
| **実行時間** | 各リクエストの Time | 閾値 `max_response_time_ms` 以内 |
| **改善提案** | カバレッジ | 422 の境界（`a@`、`@only` 等）を Mock に追加 |

### 4.4 レポートに書くこと（Day 27 成果物）

1. **実行概要** … 日時、実 API / Mock の別 Run、Pass 数
2. **成功** … T-01, T-04, T-05
3. **失敗** … 実 API で 422 を期待して Fail した場合は「想定どおり（仮改修未反映）」と記載
4. **実行時間** … Runner 結果 JSON から
5. **改善提案** … Mock に Example 追加、Newman CI 化、email 境界値 CSV

### 4.5 モックで 422 を用意する手順（要約）

1. リクエスト `POST_users_422_email無効` に **§3.5.1 の Pre-request** を貼る
2. **Send**（実 API では 201 が返るが、送信 Body は `@` なし email になる）
3. **Save as Example** → Example の Status を **422** に編集、Body をエラー JSON に差し替え
4. `POST_users_422_email欠落` も同様に §3.5.2 の Pre-request で Send → 422 Example を作成
5. コレクションから **Mock collection** 作成
6. Environment `base_url` を Mock URL に変更し、**§3.6 の Tests** 付きで再実行 → Pass

### 4.6 実 API と Mock の結果の読み分け

| 結果 | 解釈 |
|:---|:---|
| 実 API: POST 正常 → Pass | 現行サービスは有効 email で作成応答できる |
| 実 API: POST @なし → Pass（201） | **仮改修は未反映**。異常系は Mock で見る |
| Mock: POST @なし → Pass（422） | **本番想定のテストは設計どおり** |
| GET すべて Pass | リグレ相当。参照系のデグレは今回のところなし |

---

## 5. 成果物チェックリスト

- [ ] §1 影響範囲（直接/間接/API）を文章化した
- [ ] §2 優先度付きテスト一覧（T-01〜）を作成した
- [ ] Postman に GET 2 件 + POST 正常を実装した
- [ ] POST 異常系の Pre-request（§3.5）と Tests（§3.6）を実装した
- [ ] 422 は Mock Example または観点リストでカバーした
- [ ] Collection Runner で実 API Run を実行した
- [ ] 結果をレポート形式で記録した（成功率・改善提案）

---

## 6. 学習中の Q&A（簡潔まとめ）

本演習・Mock 設定で出た質問と回答の要点です。詳細手順は §3.5〜§4.5 および [Postman_実務操作ガイド.md](./Postman_実務操作ガイド.md) を参照してください。

### Q1. 異常系の Pre-request Script は書く必要があるか？

**A.** 書くことを推奨します。正常系と同様に Body（`@` なし email 等）を Pre-request で組み立て、`last_post_body` に保存します。コードは **§3.5.1（T-02）**、**§3.5.2（T-03）** に記載しています。Tests だけでは「何を送ったか」が残りにくくなります。

---

### Q2. Environment は実 API 用と Mock 用で分けた方がよいか？

**A.** **分けることを推奨**します。

| Environment 例 | `base_url` |
|:---|:---|
| `JSONPlaceholder_実API` | `https://jsonplaceholder.typicode.com` |
| `JSONPlaceholder_Mock` | Mock 作成後にコピーした `https://....mock.pstmn.io` |

- 正常 POST・GET リグレ → **実 API**
- POST 異常（422）→ **Mock**
- コレクションは 1 つのまま、Runner で実行するフォルダを切り替えます。

---

### Q3. Mock 用 Environment の URL は後から手動で入れるか？

**A.** **はい。** Mock URL は Mock Server **作成時に Postman が発行**するため、事前には決まりません。作成後に表示された URL を `JSONPlaceholder_Mock` の `base_url` に **手動で貼り付け**て Save します。Mock を作り直した場合も URL が変わることがあるため、都度更新が必要です。

---

### Q4. 「Example の Body をエラー JSON に差し替え」とは具体的に何をするか？

**A.** 次の流れです（§4.5 補足）。

1. 実 API に **Send**（201 が返るが、ここでは Example の「枠」だけ作る）
2. **Save as Example** で Example を 1 件保存
3. リクエストの **Examples** タブでその Example を開く
4. **Status** を `201` → **`422`** に変更
5. **Body** を成功 JSON から **削除し、エラー用 JSON にすべて置き換え**（§3.6 前後のサンプル JSON 参照）
6. Example を **Save**

Mock はこの Example の内容（422 + エラー JSON）を返します。

---

### Q5. Mock Server の作成手順は？

**A.** 要点のみ（詳細は [Postman_実務操作ガイド.md §9](./Postman_実務操作ガイド.md)）。

1. コレクションに **422 などの Example が付いたリクエスト** を用意する
2. コレクション **⋯** → **Mock collection**（または New → Mock Server）
3. 表示された **Mock URL** をコピー
4. `JSONPlaceholder_Mock` の `base_url` に貼る
5. 右上で Mock Environment を選択し、`POST_users_422_*` を Send → **422** と Tests Pass を確認

---

### Q6. Mock 作成後、POST **正常**リクエストでエラーになるのはなぜか？

**A.** 主な原因は **Mock Environment のまま正常 POST を実行している**ことです。

| 状況 | 結果 |
|:---|:---|
| Mock に `POST /users` の Example が **422 のみ** | 正常 POST でも **422** が返る |
| Tests は **201 を期待** | → **Fail** |
| Example が無い | **404** で Fail のこともある |

**対処:**

- POST 正常・GET は **JSONPlaceholder_実API** で実行する
- Mock Run では **`03_POST_Mock_異常系` のみ** チェックする
- Mock だけで正常系も回す場合は、**201 の Example を別途追加**する必要があるが、Body による切替は Mock では不安定なため、**正常は実 API / 異常は Mock** の分離が確実です（§4.6）。

---

## 関連資料（Day28 フォルダ）

| 資料 | 用途 |
|:---|:---|
| [Postman_APIテスト_知識マップ.md](./Postman_APIテスト_知識マップ.md) | Day 25〜27 全体像 |
| [Postman_実務操作ガイド.md](./Postman_実務操作ガイド.md) | 操作手順 |
| [APIテストコード実務例集.md](./APIテストコード実務例集.md) | コード例 |
| [Postman_APIテスト_トラブルシューティングガイド.md](./Postman_APIテスト_トラブルシューティングガイド.md) | 障害時 |
| [../Day26/Postman/](../Day26/Postman/) | 既存コレクション用スクリプト |

---

## 専門用語解説

| 用語 | 読み方 | 意味 |
|:---|:---|:---|
| **422 Unprocessable Entity** | — | 構文は正しいが意味的に処理できない（バリデーションエラー等） |
| **影響範囲分析** | — | 改修が及ぶ機能・データ・API の洗い出し |
| **リグレッションテスト** | — | 既存機能が壊れていないかの再確認 |
| **リグレ相当** | — | デモ API では正式なリグレ選定の流れを GET で模擬すること |
| **仮改修** | — | 実装はないが「こう変わった想定」で設計・テストする手法 |
| **Mock Server** | モックサーバー | 固定レスポンスを返す仮 API |
| **Example** | イグザンプル | Postman に保存したレスポンス例。Mock の元になる |
| **Collection Runner** | — | コレクション一括実行 |
| **エコー** | — | サーバーが受け取った値をレスポンスに含めること |
| **スモークテスト** | — | 主要経路の短時間確認 |

---

**作成日:** 2026-05-19
