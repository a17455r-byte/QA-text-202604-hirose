# 依頼プロンプト

```text
BtoBtoC ECサイトのシステム構成を説明してください。

対象ファイル:
@Day16-19/演習用/Day18-BtoBtoCサイト仕様/docs/01_アーキテクチャ設計.md
@Day16-19/演習用/Day18-BtoBtoCサイト仕様/docs/02_データベース設計.md

説明観点：
1. アーキテクチャ構成（レイヤー構造、コンポーネント）
2. データベース構成（主要なテーブル、リレーション）
3. 技術スタック（使用技術、フレームワーク）
4. テスト設計への影響（どの層をテストするか、テストの難易度）

出力形式：Markdown形式で、各観点ごとに見出しと箇条書きを使用してください
専門用語は最後に表形式で解説してください

上記のプロンプトを冒頭に記載してください
Day18フォルダに保存してください
```

# BtoBtoC ECサイト システム構成説明

## 1. アーキテクチャ構成（レイヤー構造、コンポーネント）

- **基本構成は5層構造**
  - プレゼンテーション層（Thymeleaf + HTML/CSS/JavaScript）
  - アプリケーション層（Spring MVC Controller）
  - ビジネスロジック層（Service）
  - データアクセス層（Repository / Spring Data JPA）
  - データベース層（PostgreSQL）
- **責務分離が明確**
  - 画面処理、リクエスト制御、業務ルール、永続化が層ごとに分離されている。
  - Service層でトランザクション境界（`@Transactional`）を持つ設計。
- **機能別パッケージ構成**
  - `controller` / `service` は `user`、`store`、`admin` で分離。
  - 横断機能として `order`、`payment`、`point`、`review` サービスを配置。
  - `config`（security/payment）、`batch`（job/scheduler）、`exception` など運用系も明示。
- **外部連携コンポーネント**
  - 決済代行はREST API連携（購入時・返金時）。
  - クレジットカード契約情報は管理者によるCSVアップロード（月次）で取り込み。
- **セキュリティ/運用設計**
  - Spring Security + HTTPセッション + RBAC（ロールベース認可）。
  - ログレベル（ERROR/WARN/INFO/DEBUG）や監査観点（ユーザーID、スタックトレース）を設計済み。

## 2. データベース構成（主要なテーブル、リレーション）

- **中核エンティティ**
  - `users`（購入者）と `stores`（店舗）を軸に、`orders` が両者を関連付ける。
  - `products` は `stores` と `categories` に紐づき、`product_variations`（SKU）を持つ。
- **主要リレーション**
  - `users` 1:N `addresses` / `payment_methods` / `points` / `favorite_products` / `favorite_stores` / `reviews`
  - `stores` 1:N `products` / `store_users` / `store_banners` / `coupons` / `settlements`
  - `orders` 1:N `order_items`、かつ `users`・`stores`・`addresses`・`payment_methods` を参照
  - `return_requests` は `orders`・`users`・`stores` を参照
  - `review_moderation_requests` は `reviews` と `stores` を参照
  - `categories` は自己参照（`parent_id`）で階層カテゴリを表現
- **業務ルールを支えるテーブル**
  - ポイント管理: `points`（利用開始日時 `available_from`、有効期限 `expires_at`、使用済み管理）
  - クーポン管理: `coupons` と `coupon_usages`（利用履歴）
  - 精算管理: `settlements`（`store_id + settlement_month` のユニーク）
  - 会員ランク特別条件: `credit_card_contracts`
- **整合性と性能の設計ポイント**
  - 外部キー中心のリレーションと、検索用インデックスが広く設定されている。
  - `users` / `stores` は論理削除（`deleted_at`）を採用。
  - `orders` / `order_items` の大規模化に備え、パーティショニング/アーカイブ検討を明記。
- **注意点（設計読解上）**
  - `orders` の主キーが `id` ではなく `order_number`（文字列）である点は実装・テスト時に重要。

## 3. 技術スタック（使用技術、フレームワーク）

- **バックエンド**
  - Java
  - Spring Boot
  - Spring MVC（Controller）
  - Spring Data JPA（Repository）
  - Spring Security（認証・認可）
- **フロントエンド**
  - Thymeleaf
  - HTML / CSS / JavaScript
- **データベース**
  - PostgreSQL（UTF-8、JST）
- **連携方式**
  - 決済代行: REST API
  - クレカ契約情報: CSVアップロード（月次）
- **運用系**
  - バッチ（job/scheduler）
  - ログ管理（業務イベント・障害解析）

## 4. テスト設計への影響（どの層をテストするか、テストの難易度）

- **プレゼンテーション層（難易度: 中）**
  - 画面遷移、入力バリデーション、ロール別メニュー表示、エラーメッセージを検証。
  - マルチロールUI（購入者/店舗/運営）で観点が増えるため、画面テストケース数が多くなる。
- **Controller層（難易度: 中）**
  - リクエストバリデーション、認可、HTTPステータス、例外ハンドリングを重点確認。
  - 異常系（不正パラメータ、権限不足、存在しないID）の網羅が品質を左右する。
- **Service層（難易度: 高）**
  - 業務ルールの中心であり、最重要テスト対象。
  - 例: 注文処理（在庫減算 + 決済 + 注文作成）、返金処理（ポイント相殺 + 手数料返還）、精算処理。
  - トランザクションのロールバック条件や並行更新（在庫競合）を検証する必要がある。
- **Repository/DB層（難易度: 中〜高）**
  - 外部キー、ユニーク制約、論理削除、インデックス利用を確認。
  - `order_number` 主キー採用に伴うJOIN/検索/参照整合性を重点確認。
- **外部連携層（難易度: 高）**
  - 決済APIの成功/失敗/タイムアウト/重複実行などの障害系テストが必要。
  - CSV連携はフォーマット不正、重複、部分失敗、再実行時の冪等性を検証。
- **バッチ・非同期処理（難易度: 高）**
  - スケジューラ起動、再実行性、障害復旧、データ再集計をテスト。
  - 時刻依存（JST、月次判定、期限切れ）と大量データ条件で結果がぶれないか確認。
- **推奨テストレイヤ戦略**
  - Unit: Serviceの業務ルール・計算ロジック中心
  - Integration: Controller-Service-Repository-DB一連の整合性確認
  - E2E: 購入〜出荷〜返品〜返金、出店審査〜精算、レビュー申請〜裁定の業務シナリオ

## 専門用語解説

| 用語 | 説明 |
| --- | --- |
| 3層/多層アーキテクチャ | UI、業務、データアクセスなどを責務分離して構成する設計。 |
| Controller | HTTPリクエストを受け付け、Serviceへ処理委譲する層。 |
| Service | 業務ルールやトランザクションを実装する層。 |
| Repository | DBアクセスを抽象化し、永続化処理を担う層。 |
| RBAC | Role-Based Access Control。ロール単位で権限を制御する方式。 |
| `@Transactional` | Springでトランザクション境界を定義するためのアノテーション。 |
| 外部キー（FK） | テーブル間の参照整合性を保証する制約。 |
| 論理削除 | レコードを物理削除せず、削除フラグ/日時で無効化する方式。 |
| 冪等性 | 同じ操作を複数回実行しても結果が不整合にならない性質。 |
| N+1問題 | ORM利用時に不要な追加SQLが大量発行される性能問題。 |
| パーティショニング | テーブルを条件（例: 日付）で分割し、性能と運用性を高める手法。 |
| E2Eテスト | ユーザー操作起点でシステム全体の連携を検証するテスト。 |
