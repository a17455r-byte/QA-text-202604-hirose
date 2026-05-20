# 従業員管理システム 設計書

| 項目 | 内容 |
|------|------|
| プロジェクト名 | emp_management（ExEmpManagementBugfixApplication） |
| リポジトリ | emp_management_202604-a |
| バージョン | 0.0.1-SNAPSHOT |
| 作成日 | 2026年5月19日 |
| 対象読者 | 開発者・QA・運用担当 |

---

## 1. 概要

### 1.1 目的

本システムは、**管理者**がログインしたうえで**従業員情報の参照・更新**を行う Web アプリケーションである。あわせて、管理者自身の**新規登録**、**ログイン／ログアウト**、**パスワード再設定（リマインダー）** を提供する。

### 1.2 利用者

| 利用者 | 説明 |
|--------|------|
| 管理者（Administrator） | システムにログインし、従業員一覧・詳細の閲覧・編集を行う |
| 未登録ユーザー | 管理者登録画面から自身を登録できる（初回セットアップ想定） |

### 1.3 スコープ

| 含む | 含まない |
|------|----------|
| 管理者登録・ログイン・ログアウト | 従業員の新規登録・削除 |
| 従業員一覧（名前検索） | 画像アップロード・変更 |
| 従業員詳細の参照・更新 | Spring Security による URL ベース認可（Filter チェーン未使用） |
| パスワードリマインダー（メール経由） | REST API / モバイルアプリ |

---

## 2. システム構成

### 2.1 全体構成図

```mermaid
flowchart TB
    subgraph Client["クライアント"]
        Browser["Web ブラウザ"]
    end

    subgraph App["アプリケーション（ホスト）"]
        SpringBoot["Spring Boot 3.4.2<br/>ポート 8080（デフォルト）"]
        Thymeleaf["Thymeleaf テンプレート"]
        Interceptor["LoginCheckInterceptor"]
    end

    subgraph Docker["Docker Compose"]
        PG["PostgreSQL 16<br/>localhost:5432"]
        Mailpit["Mailpit<br/>SMTP:1025 / UI:8025"]
    end

    Browser --> SpringBoot
    SpringBoot --> Thymeleaf
    SpringBoot --> Interceptor
    SpringBoot --> PG
    SpringBoot --> Mailpit
```

### 2.2 実行環境

| コンポーネント | 役割 | 接続先 |
|----------------|------|--------|
| Spring Boot アプリ | MVC・ビジネスロジック | ホスト上で起動 |
| PostgreSQL | 永続化 | `jdbc:postgresql://localhost:5432/emp_management` |
| Mailpit | 開発用 SMTP・メール確認 UI | SMTP `127.0.0.1:1025`、UI `http://localhost:8025` |

**起動手順（開発）**

1. `docker compose up -d`（PostgreSQL・Mailpit）
2. `documents/sql/sql.txt` を DB に適用（初回のみ。テーブル・サンプルデータ作成）
3. `./mvnw spring-boot:run` または IDE から `ExEmpManagementBugfixApplication` を起動

---

## 3. 技術スタック

| 分類 | 技術 | バージョン／備考 |
|------|------|------------------|
| 言語 | Java | 17（Spring Boot 3 前提） |
| フレームワーク | Spring Boot | 3.4.2 |
| Web | Spring MVC | — |
| テンプレート | Thymeleaf | サーバーサイドレンダリング |
| DB アクセス | Spring JDBC（NamedParameterJdbcTemplate） | JPA 未使用 |
| DB | PostgreSQL | 16（Docker） |
| バリデーション | Jakarta Bean Validation | `messages.properties` でメッセージ外部化 |
| パスワード | BCrypt（spring-security-crypto） | `SecurityConfig` で Bean 定義 |
| メール | Spring Mail（JavaMailSender） | MIME テキスト |
| フロント | Bootstrap / 独自 CSS | `static/css/` |
| テスト | JUnit 5, MockMvc | `src/test/java` |
| ビルド | Maven | `mvnw` |

---

## 4. アーキテクチャ

### 4.1 レイヤー構成

本プロジェクトは **3 層アーキテクチャ（Controller → Service → Repository）** を採用する。

```mermaid
flowchart TB
    subgraph Presentation["プレゼンテーション層"]
        C1["AdministratorController"]
        C2["EmployeeController"]
        C3["PasswordReminderController"]
        F["Form / Validation"]
        T["Thymeleaf Templates"]
    end

    subgraph Business["ビジネス層"]
        S1["AdministratorService"]
        S2["EmployeeService"]
        S3["PasswordReminderService"]
        S4["AdministratorRegistrationMailService"]
    end

    subgraph Data["データアクセス層"]
        R1["AdministratorRepository"]
        R2["EmployeeRepository"]
        R3["PasswordReminderRepository"]
    end

    subgraph Infra["インフラ"]
        DB[(PostgreSQL)]
        Mail[JavaMailSender]
        Session[HttpSession]
    end

    C1 & C2 & C3 --> F
    C1 & C2 & C3 --> T
    C1 --> S1
    C2 --> S2
    C3 --> S3
    S1 --> S4
    S3 --> S1
    S1 --> R1
    S2 --> R2
    S3 --> R3
    R1 & R2 & R3 --> DB
    S3 & S4 --> Mail
    C1 & C2 --> Session
```

### 4.2 パッケージ構成

```
com.example
├── ExEmpManagementBugfixApplication.java   # 起動クラス
├── SecurityConfig.java                     # PasswordEncoder Bean
├── common/
│   └── SessionKey.java                     # セッション属性名定数
├── config/
│   ├── WebMvcConfig.java                   # インターセプター登録
│   └── TimeConfig.java                     # Clock Bean（テスト容易性）
├── controller/
│   ├── AdministratorController.java
│   ├── EmployeeController.java
│   └── PasswordReminderController.java
├── domain/
│   ├── Administrator.java
│   ├── Employee.java
│   └── PasswordReminder.java
├── form/
│   ├── InsertAdministratorForm.java
│   ├── LoginForm.java
│   ├── UpdateEmployeeForm.java
│   ├── PasswordReminderRequestForm.java
│   └── PasswordResetForm.java
├── interceptor/
│   └── LoginCheckInterceptor.java
├── repository/
│   ├── AdministratorRepository.java
│   ├── EmployeeRepository.java
│   └── PasswordReminderRepository.java
├── service/
│   ├── AdministratorService.java
│   ├── EmployeeService.java
│   ├── PasswordReminderService.java
│   └── AdministratorRegistrationMailService.java
└── validation/
    ├── NoSurroundingWhitespace.java
    └── NoSurroundingWhitespaceValidator.java
```

---

## 5. 機能設計

### 5.1 ユースケース一覧

| ID | ユースケース | 認証要否 | 主要クラス |
|----|--------------|----------|------------|
| UC-01 | 管理者を登録する | 不要 | AdministratorController#insert |
| UC-02 | ログインする | 不要 | AdministratorController#login |
| UC-03 | ログアウトする | 不要（セッション破棄） | AdministratorController#logout |
| UC-04 | 従業員一覧を表示する（名前検索可） | 要 | EmployeeController#showList |
| UC-05 | 従業員詳細を表示する | 要 | EmployeeController#showDetail |
| UC-06 | 従業員詳細を更新する | 要 | EmployeeController#update |
| UC-07 | パスワード再設定を申請する | 不要 | PasswordReminderController#requestSubmit |
| UC-08 | パスワードを再設定する | 不要（トークン） | PasswordReminderController#resetSubmit |

### 5.2 URL・画面対応表

| HTTP | URL | 画面テンプレート | 説明 |
|------|-----|------------------|------|
| GET | `/` | administrator/login.html | ログイン画面 |
| POST | `/login` | redirect → 一覧 | ログイン処理 |
| GET | `/toInsert` | administrator/insert.html | 管理者登録画面 |
| POST | `/insert` | redirect → `/` または insert | 管理者登録 |
| GET | `/logout` | redirect → `/` | ログアウト |
| GET | `/employee/showList` | employee/list.html | 従業員一覧 |
| GET | `/employee/showDetail?id={id}&mode=edit` | employee/detail.html | 詳細（`mode=edit` で編集モード） |
| POST | `/employee/update` | redirect → 詳細 | 従業員更新 |
| GET | `/password-reminder/request` | administrator/password_reminder_request.html | 再設定申請 |
| POST | `/password-reminder/request` | redirect（sent=1） | 申請送信 |
| GET | `/password-reminder/reset?token={token}` | password_reminder_reset.html / _error | 再設定入力 |
| POST | `/password-reminder/reset` | redirect → `/` | パスワード確定 |

### 5.3 処理フロー（主要）

#### 5.3.1 ログイン

```mermaid
sequenceDiagram
    participant U as ユーザー
    participant C as AdministratorController
    participant S as AdministratorService
    participant R as AdministratorRepository
    participant SE as HttpSession

    U->>C: POST /login
    C->>S: login(mail, password)
    S->>R: findByMailAddress(mail)
    alt 存在しない or BCrypt不一致
        S-->>C: null
        C-->>U: redirect / + エラーメッセージ
    else 成功
        S-->>C: Administrator
        C->>SE: administratorName = name
        C-->>U: redirect /employee/showList
    end
```

#### 5.3.2 従業員画面のアクセス制御

- `WebMvcConfig` により `/employee/**` に `LoginCheckInterceptor` を適用
- セッションに `SessionKey.ADMINISTRATOR_NAME` が無い場合、`/` へリダイレクト
- **Spring Security の Filter チェーンは未使用**（`PasswordEncoder` のみ利用）

#### 5.3.3 管理者登録（トランザクション＋メール）

1. フォームバリデーション
2. メールアドレス重複チェック（`AdministratorService#isMailAddressRegistered`）
3. パスワードを BCrypt ハッシュ化して INSERT
4. 登録完了メール送信（ログイン URL 付き）
5. メール送信失敗時は `IllegalStateException` → **トランザクションロールバック**（DB 未登録）

#### 5.3.4 パスワードリマインダー

1. メールアドレスで管理者を検索（**存在しなくても同じ完了画面**へ遷移 — 列挙攻撃対策）
2. 既存の有効トークンを論理削除（`del_flg = TRUE`）
3. 64 文字 HEX トークン（SecureRandom 32 バイト）を INSERT
4. 再設定 URL をメール送信（有効期限: デフォルト 30 分、`app.password-reminder.token-valid-minutes`）
5. 再設定 POST 時: トークン検証 → パスワード更新 → トークン論理削除

---

## 6. データベース設計

### 6.1 ER 概要

```mermaid
erDiagram
    administrators ||--o{ password_reminders : "has"
    employees {
        integer id PK
        text name
        text image
        text gender
        timestamp hire_date
        text mail_address UK
        text zip_code
        text address
        text telephone
        integer salary
        text characteristics
        integer dependents_count
    }
    administrators {
        serial id PK
        text name
        text mail_address UK
        text password
    }
    password_reminders {
        serial id PK
        integer administrator_id FK
        text random_str UK
        timestamp regist_date
        boolean del_flg
    }
```

### 6.2 テーブル定義

#### administrators（管理者）

| カラム | 型 | 制約 | 説明 |
|--------|-----|------|------|
| id | SERIAL | PK | 管理者 ID |
| name | TEXT | NOT NULL | 氏名 |
| mail_address | TEXT | NOT NULL, UNIQUE | ログイン ID 兼通知先 |
| password | TEXT | NOT NULL | BCrypt ハッシュ |

#### employees（従業員）

| カラム | 型 | 制約 | 説明 |
|--------|-----|------|------|
| id | INTEGER | PK | 従業員 ID（手動採番） |
| name | TEXT | NOT NULL | 氏名 |
| image | TEXT | NOT NULL | 画像ファイル名（表示のみ、更新対象外） |
| gender | TEXT | NOT NULL | 「男性」「女性」 |
| hire_date | TIMESTAMP | NOT NULL | 入社日 |
| mail_address | TEXT | NOT NULL, UNIQUE | メールアドレス |
| zip_code | TEXT | NOT NULL | 郵便番号（`###-####`） |
| address | TEXT | NOT NULL | 住所 |
| telephone | TEXT | NOT NULL | 電話番号 |
| salary | INTEGER | NOT NULL | 給料 |
| characteristics | TEXT | NOT NULL | 特性・備考 |
| dependents_count | INTEGER | NOT NULL, DEFAULT 0 | 扶養人数 |

**初期データ:** `documents/sql/sql.txt` に 20 件の INSERT 定義（id 1〜20）。

#### password_reminders（パスワード再設定トークン）

| カラム | 型 | 制約 | 説明 |
|--------|-----|------|------|
| id | SERIAL | PK | — |
| administrator_id | INTEGER | NOT NULL, FK → administrators(id) | 対象管理者 |
| random_str | TEXT | NOT NULL, UNIQUE | URL トークン |
| regist_date | TIMESTAMP | NOT NULL, DEFAULT now | 発行日時（有効期限判定に使用） |
| del_flg | BOOLEAN | NOT NULL, DEFAULT FALSE | 論理削除フラグ |

**インデックス:** `idx_password_reminders_administrator_id`（administrator_id）

### 6.3 SQL 初期化の扱い

| ファイル | 用途 |
|----------|------|
| `src/main/resources/schema.sql` | 起動時に `password_reminders` を CREATE（`spring.sql.init.mode: always`） |
| `documents/sql/sql.txt` | 手動実行: administrators / employees の DROP・CREATE・INSERT |
| `documents/sql/password_reminders.sql` | 手動実行用（schema.sql と同等定義） |

**注意:** `sql.txt` は `DROP TABLE` を含むため、本番では実行ポリシーを厳格に管理すること。

---

## 7. ドメイン・API 設計（クラス）

### 7.1 ドメインオブジェクト

| クラス | 説明 |
|--------|------|
| `Administrator` | id, name, mailAddress, password（ハッシュ格納） |
| `Employee` | 従業員全属性。`image` は更新 API では変更しない |
| `PasswordReminder` | トークン行。registDate は `LocalDateTime` |

### 7.2 サービス層責務

| クラス | 責務 |
|--------|------|
| `AdministratorService` | 登録・ログイン・メール重複確認・パスワード更新（@Transactional） |
| `EmployeeService` | 一覧・詳細・更新・メール重複判定 |
| `PasswordReminderService` | トークン発行・メール送信・再設定・有効トークン照会 |
| `AdministratorRegistrationMailService` | 管理者登録完了メール |

### 7.3 リポジトリ層

- すべて `NamedParameterJdbcTemplate` + 静的 `RowMapper`
- `EmployeeRepository#load`: 0 件時は `null`（例外にしない）
- `EmployeeRepository#update`: id, image 以外の業務カラムを UPDATE

---

## 8. 入力検証仕様

メッセージは `src/main/resources/messages.properties` で一元管理。

### 8.1 管理者登録（InsertAdministratorForm）

| 項目 | ルール |
|------|--------|
| 氏名 | 必須、前後空白不可、最大 20 文字 |
| メール | 必須、Email 形式、最大 50 文字、重複不可 |
| パスワード | 8〜20 文字、英大・英小・数字各 1 文字以上、前後空白不可 |
| 確認用 | パスワードと一致（`@AssertTrue`） |

### 8.2 従業員更新（UpdateEmployeeForm）

| 項目 | ルール |
|------|--------|
| 従業員名 | 必須、前後空白不可、最大 20 文字 |
| 性別 | 「男性」または「女性」 |
| 入社日 | 必須、今日以前（`@PastOrPresent`） |
| メール | Email、最大 50 文字、他従業員と重複不可 |
| 郵便番号 | `^[0-9]{3}-[0-9]{4}$` |
| 住所 | 必須、最大 100 文字 |
| 電話 | 数字と `-`、先頭末尾数字、最大 15 文字相当 |
| 給料 | 0〜1,000,000 の整数 |
| 特性 | 必須、最大 500 文字 |
| 扶養人数 | 0〜10 の半角数字（正規表現 `10` または `[0-9]`） |

### 8.3 カスタムバリデーション

- `@NoSurroundingWhitespace`: 先頭・末尾の空白を禁止（`NoSurroundingWhitespaceValidator`）

### 8.4 パスワード再設定（PasswordResetForm）

- 管理者登録と同一のパスワード強度ルール
-  hidden フィールド `token` で URL トークンを POST に引き継ぎ

---

## 9. セッション・セキュリティ設計

### 9.1 セッション属性

| キー | 定数 | 格納値 | 用途 |
|------|------|--------|------|
| 管理者表示名 | `SessionKey.ADMINISTRATOR_NAME` | 管理者の name | ヘッダ表示・ログイン判定 |
| 最終閲覧従業員 ID | `lastEmployeeDetailId`（文字列リテラル） | Integer | 詳細エラー時の戻り先決定 |

### 9.2 パスワード保護

- 保存: BCrypt（`BCryptPasswordEncoder`）
- 照合: `passwordEncoder.matches(平文, ハッシュ)`
- Spring Security の Web セキュリティモジュールは**依存に含めず**、暗号化ライブラリのみ使用

### 9.3 セキュリティ上の設計判断

| 項目 | 実装 |
|------|------|
| パスワードリマインダー | 未登録メールでも「送信しました」表示（アカウント存在の漏洩防止） |
| トークン | 64 文字 HEX、使用後論理削除、再申請で旧トークン無効化 |
| 従業員 ID 不正 | 専用エラー画面（`detail_error.html`） |

---

## 10. メール設計

### 10.1 設定（application.yml）

| 設定キー | デフォルト | 説明 |
|----------|------------|------|
| `spring.mail.host` | 127.0.0.1 | SMTP ホスト |
| `spring.mail.port` | 1025 | Mailpit 想定 |
| `app.mail.from` | noreply@example.com | 送信元 |
| `app.password-reminder.token-valid-minutes` | 30 | トークン有効分 |

環境変数 `MAIL_HOST`, `MAIL_PORT`, `MAIL_FROM`, `PASSWORD_REMINDER_TOKEN_VALID_MINUTES` 等で上書き可能。

### 10.2 メール種別

| 種別 | 件名 | トリガー |
|------|------|----------|
| 管理者登録完了 | 【従業員管理システム】管理者登録が完了しました | 管理者 INSERT 成功時 |
| パスワード再設定 | 【従業員管理システム】パスワード再設定のご案内 | リマインダー申請（管理者存在時） |

---

## 11. 画面設計（概要）

| 画面 | 主な操作 |
|------|----------|
| ログイン | メール・パスワード、登録画面・パスワード忘れへのリンク |
| 管理者登録 | 氏名・メール・パスワード・確認 |
| 従業員一覧 | 名前検索、詳細リンク、ログアウト |
| 従業員詳細 | 参照モード / 編集モード（`mode=edit`）、更新 POST |
| 従業員詳細エラー | 存在しない ID 等、一覧または直前詳細へ戻る |
| パスワード再設定申請 | メールアドレス入力 |
| パスワード再設定 | 新パスワード・確認（トークン付き URL 必須） |
| パスワード再設定エラー | トークン無効・期限切れ |

静的リソース: `src/main/resources/static/css/bootstrap.css`, `style.css`

---

## 12. 設定・運用

### 12.1 主要設定ファイル

| ファイル | 内容 |
|----------|------|
| `application.yml` | データソース、SQL init、メール、アプリ独自設定 |
| `docker-compose.yml` | PostgreSQL 16 + Mailpit |
| `messages.properties` | 画面メッセージ・バリデーション文言 |

### 12.2 環境変数（例）

```
MAIL_HOST=127.0.0.1
MAIL_PORT=1025
MAIL_FROM=noreply@example.com
PASSWORD_REMINDER_TOKEN_VALID_MINUTES=30
```

### 12.3 テスト

| 種別 | 配置例 |
|------|--------|
| 単体テスト | `AdministratorServiceTest`, `PasswordReminderServiceTest` 等 |
| Web 層テスト | `*WebMvcTest`, `EmployeeControllerTest` |
| バリデーション | `UpdateEmployeeFormValidationTest` 等 |

---

## 13. 制約・既知の留意点

1. **DB 初期化:** 従業員・管理者テーブルは `sql.txt` の手動実行が前提。`schema.sql` は `password_reminders` のみ自動作成。
2. **画像:** `employees.image` は一覧・詳細表示に使用するが、更新処理では変更しない。
3. **認証:** `/employee/**` 以外（管理者登録・パスワードリマインダー等）はインターセプター非適用。URL を知ればアクセス可能。
4. **ポート競合:** ホストで既に PostgreSQL が 5432 を使用している場合は `docker-compose.yml` のポートマッピングと JDBC URL の調整が必要。
5. **アプリ名:** Maven artifact は `emp_management`、起動クラス名は `ExEmpManagementBugfixApplication`（バグ修正演習用リポジトリ名の名残）。

---

## 14. 改訂履歴

| 版 | 日付 | 内容 |
|----|------|------|
| 1.0 | 2026-05-19 | 初版作成（ソースコードベース） |

---

## 付録 A. ソースコード参照マップ

| 機能 | Controller | Service | Repository |
|------|------------|---------|------------|
| 管理者 | AdministratorController | AdministratorService | AdministratorRepository |
| 従業員 | EmployeeController | EmployeeService | EmployeeRepository |
| PW リマインダー | PasswordReminderController | PasswordReminderService | PasswordReminderRepository |

## 付録 B. 関連ドキュメント（リポジトリ内）

- `documents/sql/sql.txt` — DB スキーマ・初期データ
- `documents/sql/password_reminders.sql` — リマインダーテーブル定義
- `isuue/` — 従業員詳細の入出力項目仕様 PDF（要件参考）
