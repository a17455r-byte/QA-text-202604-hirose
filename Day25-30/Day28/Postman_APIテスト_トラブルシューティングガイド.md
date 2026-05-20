# Postman / API テスト トラブルシューティングガイド

Postman で API テストを行う際に **よく遭遇する問題** の原因・解決方法・予防策をまとめたガイドです。

---

## 使用プロンプト（作成依頼文）

```
Postman/APIテストでよくある問題とその解決方法をまとめたガイドを作成してください。

要件：
1. よくある問題（リクエストが失敗する、テストスクリプトが実行されないなど）
2. 各問題の原因
3. 解決方法（コード例を含む）
4. 予防策

出力形式：Markdown形式で、各問題ごとに見出しと説明を含めてください
専門用語は最後に表形式で解説してください

上記のプロンプトを冒頭に記載してください
保存先はさきほどと同じです
```

**関連資料:** [Postman_実務操作ガイド.md](./Postman_実務操作ガイド.md)、[APIテストコード実務例集.md](./APIテストコード実務例集.md)

---

## 切り分けの基本フロー

問題が起きたら、次の順で確認すると早いです。

```mermaid
flowchart TD
    A[問題発生] --> B{リクエストは送れた?}
    B -->|No| C[URL・ネットワーク・Environment]
    B -->|Yes| D{ステータスは期待どおり?}
    D -->|No| E[認証・パス・メソッド・Body]
    D -->|Yes| F{Tests は実行された?}
    F -->|No| G[Scripts タブ・Syntax Error]
    F -->|Yes| H{Pass / Fail?}
    H -->|Fail| I[アサーション・期待値・データ]
```

---

## 問題 1: リクエストが送信できない（Could not send request）

### 症状

- **Send** 後に `Could not send request` や `Error: connect ECONNREFUSED`
- レスポンス欄が空、Tests が動かない

### 原因

| 原因 | 詳細 |
|:---|:---|
| URL 誤り | typo、http/https の違い、ホスト名間違い |
| サーバー未起動 | ローカル API（8080）や Docker が止まっている |
| ネットワーク | VPN、プロキシ、ファイアウォール、社内制限 |
| SSL / 証明書 | 自己署名証明書で検証失敗 |
| 変数未解決 | `{{base_url}}` が無効なホスト名になる |

### 解決方法

1. **URL をブラウザまたは curl で確認**

```bash
curl -v https://jsonplaceholder.typicode.com/users
```

2. **Environment が選択されているか**（右上ドロップダウン）
3. **変数の実際の値を確認**（Environment → 目アイコンでプレビュー）
4. ローカル API の場合はアプリ起動・ポート（8080 等）を確認
5. SSL エラー時は **一時的** に Settings → General → **SSL certificate verification** を OFF（根本対応は証明書インポート）

### 予防策

- `base_url` を Environment で一元管理し、リクエストに直書きしない
- チームで「開発用 URL 一覧」を README に記載
- ローカル開発は `docker compose ps` で DB・依存サービスの起動を手順化

---

## 問題 2: `{{変数名}}` がそのまま送信される

### 症状

- 実際の URL が `https://{{base_url}}/users` のようになる
- 404 や DNS エラー

### 原因

| 原因 | 詳細 |
|:---|:---|
| Environment 未選択 | 変数が解決されない |
| 変数名の typo | `base_url` と `baseUrl` の不一致 |
| スコープ違い | Collection 変数と Environment 変数の取り違え |
| スペース混入 | 変数値の前後に空白 |

### 解決方法

1. 右上で **正しい Environment** を選択
2. Environment 画面で Variable 名と Current Value を確認
3. URL 欄のホバーで **解決後のプレビュー** を確認（Postman の変数ハイライト）

**Pre-request で強制チェック:**

```javascript
const baseUrl = pm.environment.get("base_url");
if (!baseUrl || baseUrl.includes("{{")) {
    throw new Error("base_url が未設定です。Environment を選択してください。");
}
```

### 予防策

- コレクション説明に「必須 Environment: `開発`」と明記
- `base_url` は **末尾スラッシュなし** で統一

---

## 問題 3: 401 Unauthorized / 403 Forbidden

### 症状

- ステータス **401** または **403**
- ボディに `Unauthorized` 等

### 原因

| 原因 | 詳細 |
|:---|:---|
| トークン未設定 | `Authorization` ヘッダーがない |
| トークン期限切れ | ログイン後しばらく経過 |
| 形式違い | `Bearer` の付け忘れ、Basic と Bearer の取り違え |
| 権限不足 | 403 は認証済みだが操作不可 |

### 解決方法

**Pre-request で Bearer を付与:**

```javascript
const token = pm.environment.get("access_token");
if (!token) {
    throw new Error("access_token がありません。ログインリクエストを先に実行してください。");
}
pm.request.headers.upsert({
    key: "Authorization",
    value: "Bearer " + token
});
```

**ログインリクエストの Tests で保存:**

```javascript
if (pm.response.code === 200) {
    const json = pm.response.json();
    pm.environment.set("access_token", json.token);
}
```

**Collection Runner の場合:** ログインリクエストを **先頭** に配置し、同じ Runner で連続実行する。

### 予防策

- 認証が必要なリクエストはフォルダ `Auth` 配下にまとめる
- トークン有効期限を Tests で検知し、Console に warn を出す

---

## 問題 4: 404 Not Found（意せぬ 404）

### 症状

- 期待 **200** なのに **404**
- Mock 利用時に特に多い

### 原因

| 原因 | 詳細 |
|:---|:---|
| パス typo | `/user` vs `/users` |
| ID 不存在 | `/users/999` 等 |
| Mock に Example なし | マッチするレスポンスが無い |
| URL 連結ミス | `base_url/` + `/users` で `//users` 等 |

### 解決方法

1. 設計書・Swagger と **パス・メソッド** を照合
2. Mock の場合は該当リクエストに **Example** を保存済みか確認
3. 実 URL を Postman の **実際に送った URL** 表示で確認

**404 を期待する異常系 Tests:**

```javascript
const expectedStatus = 404;
pm.test("Status is 404", function () {
    pm.response.to.have.status(expectedStatus);
});
// 404 時はボディ詳細検証をスキップ
if (pm.response.code !== 200) {
    return;
}
```

### 予防策

- `base_url` 末尾に `/` を付けない運用
- Mock と実 API で **同じパス構造** の Example を用意

---

## 問題 5: Tests スクリプトが実行されない

### 症状

- **Test Results** が 0 件
- Send しても Pass / Fail が出ない

### 原因

| 原因 | 詳細 |
|:---|:---|
| Scripts 未記載 | Tests タブが空 |
| **Pre-request にだけ** 書いた | Tests タブに書く必要がある |
| リクエスト失敗 | 送信自体が失敗すると Tests は実行されない場合がある |
| 保存忘れ | Ctrl+S / Save していない |

### 解決方法

1. リクエスト下部 **Scripts** → **Tests** タブを開く
2. 最小のテストを入れて Save → Send:

```javascript
pm.test("Smoke test", function () {
    pm.response.to.have.status(200);
});
```

3. 下部 **Test Results** タブを確認

### 予防策

- コレクション複製時に Tests がコピーされているか確認
- 新規リクエスト用の **Tests テンプレート** を README に置く

---

## 問題 6: SyntaxError / ReferenceError（スクリプトエラー）

### 症状

- Tests または Pre-request で赤エラー
- `SyntaxError: Unexpected token`
- `ReferenceError: userId is not defined`

### 原因

| 原因 | 詳細 |
|:---|:---|
| Markdown 混入 | ` ``` ` をそのまま貼付 |
| 変数未定義 | `userId` を宣言せず使用 |
| スクリプト混在 | CSV 用と単体用の Pre-request を混ぜた |
| JSON パース前参照 | 失敗レスポンスで `pm.response.json()` |

### 解決方法

**Markdown フェンスを削除** — 貼るのは JavaScript のみ。

**CSV + 単体の Pre-request を統一:**

```javascript
const userId = pm.iterationData.get("user_id")
    || pm.environment.get("user_id")
    || "1";
pm.environment.set("user_id", String(userId));
```

**JSON パースは try/catch:**

```javascript
let json;
try {
    json = pm.response.json();
} catch (e) {
    pm.test("Valid JSON", function () {
        pm.expect.fail(e.message);
    });
    return;
}
```

### 予防策

- 例集からコピーするときは **コードブロック内のみ**
- Pre-request と Tests を **1 パターンに統一** してから Runner 用に拡張

---

## 問題 7: すべての Tests が Fail（ステータス不一致）

### 症状

- 以前 Pass していたのに一斉に Fail
- `expected 200 to equal 404` 等

### 原因

| 原因 | 詳細 |
|:---|:---|
| 環境の取り違え | stg / prod、Mock / 実 API |
| データ変更 | DB のテストデータが変わった |
| 期待値の硬编码 | 固定 name が実データと不一致 |
| 認証切れ | 401 が返っている |

### 解決方法

1. **Response** の実際のステータス・Body を確認
2. 右上 **Environment** を確認
3. 期待値を Environment 化:

```javascript
const expectedStatus = parseInt(pm.environment.get("expected_status") || "200", 10);
pm.test("Status is " + expectedStatus, function () {
    pm.response.to.have.status(expectedStatus);
});
```

### 予防策

- 固定値アサーションは **最小限** にし、構造・型中心の Tests も併用
- 環境切替チェックリストを Runner 前に実施

---

## 問題 8: JSON のプロパティ検証で Fail

### 症状

- `expected { id: 1 } to have property 'foo'`
- `Cannot read properties of undefined`

### 原因

| 原因 | 詳細 |
|:---|:---|
| API 仕様変更 | フィールド名変更・削除 |
| 階層の取り違え | `user.address.city` vs `user.city` |
| 空レスポンス | 204 No Content、404 の `{}` |
| 配列 vs オブジェクト | 一覧をオブジェクトとして扱った |

### 解決方法

**存在チェックを段階的に:**

```javascript
pm.test("Has address", function () {
    pm.expect(json).to.have.property("address");
});
pm.test("address has city", function () {
    pm.expect(json.address).to.have.property("city");
});
```

**配列かどうかを先に確認:**

```javascript
pm.test("Response is array", function () {
    pm.expect(json).to.be.an("array");
});
```

### 予防策

- OpenAPI / 設計書と Tests を **同期してレビュー**
- 必須フィールドリストをコメントで Tests 上部に記載

---

## 問題 9: Collection Runner / CSV が意図どおり動かない

### 症状

- 全イテレーションで同じ `user_id`
- 4 回目以降で `undefined` エラー
- CSV を選んでも反映されない

### 原因

| 原因 | 詳細 |
|:---|:---|
| CSV 未選択 | Data にファイルが設定されていない |
| Pre-request 未設定 | `pm.iterationData` を読んでいない |
| Iterations 過多 | CSV 行数より Iterations が大きい |
| 列名 typo | `user_id` vs `userid` |
| URL に変数なし | 固定 URL `/users/1` のまま |

### 解決方法

**Pre-request:**

```javascript
const row = {
    user_id: pm.iterationData.get("user_id"),
    expected_status: pm.iterationData.get("expected_status")
};
const userId = row.user_id || pm.environment.get("user_id") || "1";
pm.environment.set("user_id", String(userId));
console.log("[DD] iteration=" + pm.info.iteration + ", user_id=" + userId);
```

**Runner 設定:**

| 項目 | 値 |
|:---|:---|
| URL | `{{base_url}}/users/{{user_id}}` |
| Data | `users_data_driven.csv` |
| Iterations | CSV のデータ行数と同じ |

**Iterations 過多時のガード:**

```javascript
const userId = pm.iterationData.get("user_id");
if (!userId) {
    throw new Error("iteration " + pm.info.iteration + ": CSV にデータがありません。Iterations を減らしてください。");
}
```

### 予防策

- CSV を Git 管理し、列名をドキュメント化
- 初回は 2 行だけの CSV で動作確認

---

## 問題 10: モックサーバーが期待どおり返さない

### 症状

- Mock URL なのに 404
- 返却 JSON が Example と違う

### 原因

| 原因 | 詳細 |
|:---|:---|
| Example なし | リクエストに保存例が無い |
| メソッド不一致 | GET の Example だけで POST を送っている |
| `base_url` 未切替 | まだ実 API を向いている |
| パス不一致 | Mock はパス完全一致でマッチ |

### 解決方法

1. **Send** → 期待レスポンス → **Save as Example**
2. Mock URL を `base_url` に設定
3. 再度 Send し、URL が `*.mock.pstmn.io` か確認

### 予防策

- Mock 用 Environment（`Mock`）を dev / stg と分ける
- Example 名にステータスコードを含める（`200_users_list`）

---

## 問題 11: POST が成功するがデータが残らない

### 症状

- **201 Created** なのに GET 一覧に反映されない
- 2 回目 POST で同じように 201

### 原因

| 原因 | 詳細 |
|:---|:---|
| デモ API の仕様 | JSONPlaceholder は **永続化しない** |
| 別環境の DB | 作成先と参照先が違う |
| キャッシュ | 中間キャッシュ（まれ） |

### 解決方法

- API 仕様を確認（研修 API は擬似成功のみのことが多い）
- Tests は **レスポンスのエコーと 201** を検証し、永続化は別 E2E / DB テストに任せる

```javascript
pm.test("Status is 201", function () {
    pm.response.to.have.status(201);
});
pm.test("Response has id", function () {
    pm.expect(pm.response.json()).to.have.property("id");
});
// 「一覧に増えていること」は JSONPlaceholder では検証しない
```

### 予防策

- デモ API と実 API で **Tests の期待値を分ける**（コメントで明記）

---

## 問題 12: Newman / CI でローカルと結果が違う

### 症状

- Postman GUI では Pass、CI では Fail
- 環境変数が効かない

### 原因

| 原因 | 詳細 |
|:---|:---|
| Environment JSON 未コミット | CI に変数が無い |
| Secrets 未設定 | `api_key` が空 |
| パス違い | `newman run` の相対パス誤り |
| ネットワーク | CI から社内 API に届かない |

### 解決方法

```bash
npx newman run path/to/collection.json \
  -e path/to/environment.json \
  --env-var "base_url=https://jsonplaceholder.typicode.com"
```

GitHub Actions では Secrets:

```yaml
env:
  API_KEY: ${{ secrets.API_KEY }}
```

### 予防策

- ローカルで **同じ newman コマンド** を実行してから PR
- Collection / Environment を PR に含める

---

## 問題 13: レスポンス時間の Tests が不安定（フレーク）

### 症状

- たまに `Response time < 3000ms` が Fail
- ネットワーク次第で揺れる

### 原因

| 原因 | 詳細 |
|:---|:---|
| 閾値が厳しすぎ | 本番 RTT を考慮していない |
| 同時実行 | Runner で大量リクエスト |
| 外部 API | 公開デモ API の負荷 |

### 解決方法

- Environment で閾値を緩める（CI 用 `5000`、ローカル `3000`）
- 性能テストは **専用ツール**（k6 等）に分離し、Postman Tests では緩い閾値のみ

```javascript
const maxMs = parseInt(pm.environment.get("max_response_time_ms") || "5000", 10);
pm.test("Response time < " + maxMs + "ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(maxMs);
});
```

### 予防策

- Postman の性能 Tests は **スモーク** 程度に留める

---

## クイック診断表

| 症状 | まず見る場所 |
|:---|:---|
| 送れない | URL、Environment、サーバー起動、curl |
| 401 / 403 | Authorization、トークン、実行順序 |
| 404 | パス、Mock Example、base_url |
| Tests 0 件 | Tests タブ、Save、送信成功 |
| Script エラー | Syntax、未定義変数、Markdown 混入 |
| CSV 効かない | Data 選択、Pre-request、Iterations |
| 全部 Fail | Environment、実レスポンス Body |
| CI のみ Fail | newman コマンド、Environment JSON、Secrets |

---

## 専門用語解説

| 用語 | 読み方 | 意味 |
|:---|:---|:---|
| **ECONNREFUSED** | — | 接続先が拒否されたときのネットワークエラー |
| **Environment** | エンバイロメント | Postman の環境変数セット |
| **iterationData** | — | Runner の CSV 1 行分のデータ |
| **Example** | イグザンプル | モック用に保存したレスポンス例 |
| **Mock Server** | モックサーバー | 固定レスポンスを返す仮 API |
| **Newman** | ニューマン | Postman コレクションの CLI 実行ツール |
| **フレーク** | — | 実行のたびに結果がぶれる不安定なテスト |
| **SyntaxError** | — | JavaScript の文法エラー |
| **ReferenceError** | — | 未定義の変数・関数を参照したエラー |
| **Bearer Token** | ベアラートークン | `Authorization: Bearer ...` 形式の認証 |
| **SSL verification** | — | HTTPS 証明書の検証設定 |
| **アサーション** | — | 期待と実際を比較する判定 |
| **スモークテスト** | — | 主要機能がおおむね動くかの短い確認 |

---

**作成日:** 2026-05-19
