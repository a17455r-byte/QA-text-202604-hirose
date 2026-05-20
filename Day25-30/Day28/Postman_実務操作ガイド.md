# Postman 実務操作ガイド（QA向け）

実務で頻繁に使う Postman 操作を、手順・トラブルシュート・ベストプラクティス付きでまとめたリファレンスです。

---

## 使用プロンプト（作成依頼文）

```
実務でよく使うPostman操作をまとめたガイドを作成してください。

要件：
1. よく使う操作（リクエスト送信、コレクション管理、環境変数設定など）
2. 各操作の説明と手順
3. よくある問題と解決方法
4. ベストプラクティス

出力形式：Markdown形式で、各操作ごとに見出しと説明を含めてください
専門用語は最後に表形式で解説してください

上記のプロンプトを冒頭に記載してください
保存先はさきほどと同じです
```

**関連資料:** [Postman_APIテスト_知識マップ.md](./Postman_APIテスト_知識マップ.md)、[../Day26/Postman/Postman基本操作_QAエンジニア向け.md](../Day26/Postman/Postman基本操作_QAエンジニア向け.md)

---

## 目次

1. [初回セットアップ](#1-初回セットアップ)
2. [リクエストの送信](#2-リクエストの送信)
3. [コレクションの管理](#3-コレクションの管理)
4. [環境変数の設定と切り替え](#4-環境変数の設定と切り替え)
5. [Pre-request Script / Tests](#5-pre-request-script--tests)
6. [Collection Runner（一括実行）](#6-collection-runner一括実行)
7. [データ駆動テスト（CSV）](#7-データ駆動テストcsv)
8. [エクスポート・インポート・共有](#8-エクスポートインポート共有)
9. [モックサーバー](#9-モックサーバー)
10. [実行結果のエクスポートとレポート](#10-実行結果のエクスポートとレポート)
11. [よくある問題と解決方法](#11-よくある問題と解決方法)
12. [ベストプラクティス](#12-ベストプラクティス)

---

## 1. 初回セットアップ

### 説明

Postman を業務で使うための最小構成は **Workspace → Collection → Environment** です。

### 手順

| 順序 | 操作 |
|:---:|:---|
| 1 | [Postman](https://www.postman.com/downloads/) をインストールし、必要ならアカウント作成 |
| 2 | **Workspaces** でチーム用または個人用 Workspace を作成 |
| 3 | **Collections** → **+** でコレクション作成（例: `プロジェクト名_API`） |
| 4 | **Environments** → **+** で環境作成（例: `dev`, `stg`） |
| 5 | 右上の環境ドロップダウンで **使用する Environment を選択** |

### 実務のポイント

- プロジェクトごとに Workspace を分けると、コレクションの混在を防げます。
- 「環境未選択」のまま Send すると `{{base_url}}` が未解決になりやすいです。

---

## 2. リクエストの送信

### 説明

1 件の API を手動で叩き、仕様確認・不具合再現・デバッグに使います。

### 手順

1. コレクション内で **Add request**、または **+** タブで新規リクエスト
2. **メソッド**（GET / POST / PUT / DELETE / PATCH）を選択
3. **URL** を入力（例: `{{base_url}}/users/1`）
4. 必要に応じて設定:

| タブ | 用途 |
|:---|:---|
| **Params** | クエリ文字列（`?name=foo`） |
| **Authorization** | Bearer Token、Basic 認証など |
| **Headers** | `Content-Type: application/json` 等 |
| **Body** | POST/PUT 時の JSON（raw → JSON） |

5. **Send** をクリック
6. 下部 **Response** で確認:
   - **Status**（200, 404 等）
   - **Time**（応答時間）
   - **Body**（JSON の中身）
   - **Headers**（Content-Type 等）

### メソッド別の実務メモ

| メソッド | 典型用途 | Body |
|:---|:---|:---|
| GET | 取得・一覧・検索 | 通常なし |
| POST | 作成 | JSON あり |
| PUT / PATCH | 更新 | JSON あり |
| DELETE | 削除 | 通常なし |

### 実務のポイント

- 不具合報告時は **実際に送った URL・メソッド・Body・レスポンス** をセットで残す。
- JSONPlaceholder 等のデモ API は **POST しても永続化されない** 場合がある（仕様確認必須）。

---

## 3. コレクションの管理

### 説明

コレクションは API テストの **テストスイート** です。Runner・Export・CI の単位になります。

### 手順（作成・整理）

| 操作 | 手順 |
|:---|:---|
| **作成** | Collections → **+** → 名前を付ける |
| **リクエスト追加** | コレクション → **Add request** |
| **既存リクエストの保存** | リクエスト → **Save** → コレクションを選択 |
| **フォルダ分け** | コレクション → **Add folder**（機能・メソッド単位） |
| **複製** | リクエスト右クリック → **Duplicate**（異常系のベースに便利） |
| **説明の記載** | リクエストまたはコレクションの **Documentation** / Description |

### 命名の例（実務）

```
GET_users_200_一覧が配列を返す
POST_login_401_パスワード誤り
GET_employee_{id}_404_存在しないID
```

### 実務のポイント

- フォルダは **2〜3 階層まで**。深すぎると Runner での選択が煩雑。
- コレクションを **定期的に Export** し Git 管理する（後述）。

---

## 4. 環境変数の設定と切り替え

### 説明

`{{変数名}}` で URL・トークン・ID を切り替え、**同じコレクションを dev / stg で使い回す** ための仕組みです。

### 手順

1. **Environments** → 対象環境 → **Add variable**
2. 例:

| Variable | Initial / Current Value |
|:---|:---|
| `base_url` | `https://api-dev.example.com` |
| `api_key` | （開発用キー。本番は Secrets） |
| `user_id` | `1` |

3. 右上ドロップダウンで環境を **選択**
4. リクエスト URL: `{{base_url}}/users/{{user_id}}`

### 変数の種類（使い分け）

| 種類 | 設定場所 | 実務用途 |
|:---|:---|:---|
| **Environment** | Environments 画面 | 環境ごとの URL・認証 |
| **Collection variable** | コレクション Variables | コレクション共通のデフォルト |
| **グローバル** | Globals | あまり使わない（漏洩リスク） |
| **Tests で set** | `pm.environment.set` | ログイン後の token、前リクエストの id |

### 実務のポイント

- `base_url` は **末尾スラッシュなし**（`...com` + `/users`）。
- 本番の API キーは Postman に直書きせず、**CI の Secrets + Newman `--env-var`** を検討。

---

## 5. Pre-request Script / Tests

### 説明

| スクリプト | タイミング | 実務用途 |
|:---|:---|:---|
| **Pre-request** | Send **前** | 認証ヘッダー付与、タイムスタンプ、CSV/配列から変数設定 |
| **Tests** | レスポンス **後** | ステータス・JSON・時間の自動判定（`pm.test`） |

### 手順（Tests の追加）

1. リクエスト下部 **Scripts** タブ → **Tests**
2. 例:

```javascript
pm.test("Status is 200", function () {
    pm.response.to.have.status(200);
});

const json = pm.response.json();
pm.test("Has id", function () {
    pm.expect(json).to.have.property("id");
});

// 次のリクエスト用に保存
pm.environment.set("user_id", String(json.id));
```

3. **Send** → **Test Results** で Pass / Fail を確認

### Pre-request の例

```javascript
const token = pm.environment.get("access_token");
if (token) {
    pm.request.headers.upsert({
        key: "Authorization",
        value: "Bearer " + token
    });
}
```

### 実務のポイント

- テスト名は **何を検証しているか** が分かる文言に（レポートで読むため）。
- Pre-request と Tests を **CSV 用・単体用で混ぜない**（`userId` 未定義エラーの原因）。

---

## 6. Collection Runner（一括実行）

### 説明

コレクション内の複数リクエストを **連続実行** し、回帰テスト・スモークテストに使います。

### 手順

1. コレクション右クリック → **Run collection**（または **Run** ボタン）
2. **Collection Runner** 画面で設定:

| 項目 | 推奨 |
|:---|:---|
| Select requests | 実行するリクエストにチェック |
| Environment | dev / stg 等を選択 |
| Iterations | 1（CSV なし時）または CSV 行数 |
| Delay | 必要なら 100〜500ms（レート制限対策） |
| Data | CSV ファイル（データ駆動時） |

3. **Run** をクリック
4. 完了後、Pass / Fail 数・各リクエストの時間を確認

### 実務のポイント

- ログイン → 一覧 → 詳細 のように **実行順序が意味を持つ** ときは、フォルダ順・リクエスト順を固定する。
- 失敗時は Runner 結果から該当リクエストを開き、**Console** も確認する。

---

## 7. データ駆動テスト（CSV）

### 説明

同じリクエストを **複数パターンの入力** で繰り返し実行します。

### 手順

1. CSV を用意（例）:

```csv
user_id,expected_status
1,200
2,200
999,404
```

2. Pre-request で CSV 列を環境変数に反映:

```javascript
const userId = pm.iterationData.get("user_id") || pm.environment.get("user_id");
pm.environment.set("user_id", String(userId));
```

3. Tests で期待ステータスを検証:

```javascript
const expected = parseInt(pm.iterationData.get("expected_status") || "200", 10);
pm.test("Status is " + expected, function () {
    pm.response.to.have.status(expected);
});
```

4. Runner の **Data** → **Select File** で CSV を選択
5. **Iterations** = データ行数

### CSV を使わない代替

Pre-request 内に `testData` 配列を書き、`pm.info.iteration` で参照（小規模向け）。

### 実務のポイント

- CSV は **Git 管理** し、列名と `pm.iterationData.get("列名")` を一致させる。
- 404 行は Tests で **ボディ検証をスキップ** する分岐を入れる。

---

## 8. エクスポート・インポート・共有

### 説明

コレクション・環境を JSON で共有し、**バックアップ・レビュー・CI（Newman）** に使います。

### 手順

| 操作 | 手順 |
|:---|:---|
| **コレクション Export** | コレクション **⋯** → **Export** → **Collection v2.1** |
| **環境 Export** | Environment **⋯** → **Export** |
| **Import** | **Import** → ファイルまたは URL |
| **チーム共有** | Workspace 上でメンバー招待、または Export JSON を PR に添付 |

### 実務のポイント

- PR では **Collection + Environment（秘密情報は除く）** を同梱。
- Export は **Tests 修正のたびに更新** し、陳腐化を防ぐ。

---

## 9. モックサーバー

### 説明

バックエンドが未完了、または異常系を固定したいときに **仮の API** を Postman 上でホストします。

### 手順

1. 各リクエストで **Send** → **Save Response** → **Save as Example**
2. コレクション **⋯** → **Mock collection**（または New → Mock Server）
3. 表示された **Mock URL** をコピー
4. Environment の `base_url` を Mock URL に変更
5. Runner または Send で実行

### 実務のポイント

- Example の JSON は **契約（OpenAPI / 設計書）** と一致させる。
- 実 API ができたら `base_url` を差し替えて **同じ Tests** で回帰。

---

## 10. 実行結果のエクスポートとレポート

### 説明

Runner 結果を JSON で保存し、**テストレポート・証跡・AI 要約** の入力にします。

### 手順

1. Collection Runner 完了後 **Export Results**（バージョンにより **View Results** → Export）
2. `postman_test_run.json` 等を保存
3. レポートに含める項目:
   - 実行日時、Pass / Fail 数、成功率
   - 失敗テスト名と原因
   - リクエスト別レスポンス時間

### CI（Newman）の概要

```bash
npx newman run collection.json -e environment.json -r cli,json
```

終了コード **0 = 成功**、非 0 = Fail あり（パイプラインでブロック可能）。

---

## 11. よくある問題と解決方法

| 症状 | 想定原因 | 解決方法 |
|:---|:---|:---|
| `Could not send request` | ネットワーク、URL 誤り、サーバー停止 | URL・VPN・ファイアウォールを確認。curl でも再現するか |
| `{{base_url}}` がそのまま表示 | Environment 未選択、変数名 typo | 右上で Environment を選択。変数名を一致させる |
| 401 Unauthorized | トークン未設定・期限切れ | Pre-request で Authorization。ログインリクエストを先に実行 |
| 404 on Mock | Example なし、パス不一致 | Example を追加。パスが `/users` と完全一致か確認 |
| Tests は Pass だが値がおかしい | 別環境のデータ、キャッシュ | Environment と DB 状態を確認 |
| CSV 実行で同じ id のまま | Pre-request 未設定、CSV 未選択 | `pm.iterationData` で `user_id` を set。Data に CSV を指定 |
| `userId is not defined` | スクリプト混在、変数未定義 | CSV 用と単体用の Pre-request を整理 |
| 末尾 ` ``` ` で SyntaxError | Markdown をそのまま貼付 | コードフェンスを削除 |
| Iteration 4 以降で落ちる | 配列・CSV より Iterations が多い | Iterations をデータ件数に合わせる |
| POST が 201 なのに DB にない | デモ API の仕様 | JSONPlaceholder 等は永続化しない。仕様を確認 |
| SSL エラー | 社内プロキシ・証明書 | Settings → SSL verification  OFF は **一時的のみ**。根本は証明書設定 |
| Runner が遅い／落ちる | 大量リクエスト、レート制限 | Delay を入れる。リクエストを分割 |

---

## 12. ベストプラクティス

### コレクション設計

| プラクティス | 理由 |
|:---|:---|
| 1 リクエスト = 1 検証目的 | 失敗時の特定が容易 |
| フォルダは機能単位 | Runner で部分実行しやすい |
| Description に前提・期待結果を書く | 引き継ぎ・レビューが楽 |
| 正常系と異常系を分ける | 運用時の選択が明確 |

### 環境・秘密情報

| プラクティス | 理由 |
|:---|:---|
| dev / stg / prod を Environment で分離 | 誤本番アクセス防止 |
| API キーは Current Value を共有しない | 漏洩リスク |
| `base_url` 末尾スラッシュなし | URL 連結ミス防止 |

### スクリプト

| プラクティス | 理由 |
|:---|:---|
| Tests にステータス・主要項目・時間 | 最低限の自動回帰 |
| 失敗時に `pm.response.text()` を log | デバッグが速い |
| 共通処理は Collection Pre-request に集約 | 保守性（`globalThis` パターン等） |

### 運用・チーム

| プラクティス | 理由 |
|:---|:---|
| Export JSON を Git 管理 | 差分レビュー・履歴 |
| スモークは Runner、本番前は Newman CI | 属人化防止 |
| 実行結果 JSON をレポート化 | 監査・リリース証跡 |
| デモ API と本番 API で Tests の期待値を分ける | 偽陽性防止 |

### QA ワークフロー例

```
改修受け入れ
  → 影響 API をコレクションで特定（Day 25 の延長）
  → 手動 Send で再現
  → Tests 追加・Runner
  → PR で Newman
  → レポートをチケットに添付
```

---

## クイックリファレンス

| やりたいこと | 操作 |
|:---|:---|
| 1 件だけ試す | Send |
| まとめて実行 | Collection Runner |
| パターンを増やす | CSV + Data |
| 環境を変える | Environment 切替 |
| チームで共有 | Export / Import |
| CI で回す | Newman |
| バックエンドなし | Mock Server |
| 結果を残す | Export Results JSON |

---

## 専門用語解説

| 用語 | 読み方 | 意味 |
|:---|:---|:---|
| **Postman** | ポストマン | API の送信・検証・自動化用 GUI ツール |
| **Workspace** | ワークスペース | Postman 上の作業領域（チーム／個人） |
| **Collection** | コレクション | リクエストと Tests のまとまり |
| **Environment** | エンバイロメント | 環境ごとの変数セット |
| **リクエスト** | — | HTTP でサーバーへ送る 1 回分の問い合わせ |
| **レスポンス** | — | サーバーからの応答（ステータス・ヘッダー・ボディ） |
| **HTTP メソッド** | — | GET / POST / PUT / DELETE 等の操作種別 |
| **ステータスコード** | — | 結果を示す 3 桁の数字（200, 404 等） |
| **エンドポイント** | — | API の URL パス（例: `/users/1`） |
| **Pre-request Script** | プリリクエスト | 送信前に実行する JavaScript |
| **Tests** | テスト | 受信後の自動検証スクリプト |
| **pm.test** | — | Tests 内で Pass/Fail を記録する関数 |
| **Collection Runner** | コレクションランナー | コレクションの一括実行機能 |
| **iterationData** | — | Runner の CSV 1 行分のデータ |
| **Example** | イグザンプル | リクエストに紐づく保存済みレスポンス例 |
| **Mock Server** | モックサーバー | 固定レスポンスを返す仮 API |
| **Newman** | ニューマン | Postman コレクションの CLI 実行ツール |
| **Export / Import** | — | コレクション等を JSON で入出力すること |
| **Bearer Token** | ベアラートークン | `Authorization: Bearer <token>` 形式の認証 |
| **スモークテスト** | — | 主要機能がおおむね動くかの短時間確認 |

---

**作成日:** 2026-05-19
