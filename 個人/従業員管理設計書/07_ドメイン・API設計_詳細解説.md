# 7. ドメイン・API 設計（クラス）— 詳細解説

> **対象読者:** 駆け出しの IT エンジニア  
> **元設計書:** [emp_management_設計書.md](./emp_management_設計書.md) 第 7 章  
> ※ 本システムは **REST API ではなく** サーバー MVC + 画面遷移です。「API」は **クラス間の役割分担** の意味で使われています。

---

## この章で学ぶこと

Java クラスが **データの形（Domain）** と **処理の責務（Service / Repository）** をどう分けているかを理解します。

---

## 7.1 ドメインオブジェクトとは

DB の 1 行、またはその一部を **Java の型** で表現したものです。画面用の Form とは分けます。

| クラス | 主なフィールド | 対応テーブル |
|:---|:---|:---|
| `Administrator` | id, name, mailAddress, password（ハッシュ） | administrators |
| `Employee` | 従業員全属性（image 含む） | employees |
| `PasswordReminder` | トークン行。registDate は `LocalDateTime` | password_reminders |

### Domain と Form の違い

| | Domain | Form |
|:---|:---|:---|
| 目的 | DB・業務データの表現 | 画面入力の受け皿 |
| バリデーション | 基本的に Repository 層で信頼できるデータ | `@NotBlank` など多数 |
| 例 | DB から読んだ Employee | ユーザーが編集画面で送った UpdateEmployeeForm |

**なぜ分けるか:** 画面項目と DB カラムが 1:1 でない場合や、入力中だけの「確認用パスワード」などを Form だけに持たせるためです。

---

## 7.2 サービス層の責務

### AdministratorService

| 処理 | 内容 |
|:---|:---|
| 登録 | ハッシュ化 → INSERT。`@Transactional` |
| ログイン | メール検索 + BCrypt 照合 |
| メール重複 | 登録前チェック |
| パスワード更新 | リマインダー完了時など |

**@Transactional:** メソッド内の DB 操作を 1 つの単位にまとめ、例外時にロールバックします。

### EmployeeService

| 処理 | 内容 |
|:---|:---|
| 一覧 | 名前検索（部分一致） |
| 詳細 | ID 指定で 1 件取得 |
| 更新 | 他従業員とのメール重複チェック後、Repository へ |
| メール重複 | 更新時は **自分以外** と重複しないか |

### PasswordReminderService

| 処理 | 内容 |
|:---|:---|
| トークン発行 | 旧トークン無効化 → 新規 INSERT → メール |
| 再設定 | トークン検証 → パスワード更新 → トークン無効化 |
| 有効トークン照会 | 期限・del_flg を確認 |

### AdministratorRegistrationMailService

- 管理者登録成功時の **完了メール** 専用。
- メール本文組み立てと送信を Service に閉じ込め、Controller を薄く保ちます。

### サービス間の依存

- `PasswordReminderService` → `AdministratorService`（パスワード更新）
- `AdministratorService` → `AdministratorRegistrationMailService`（登録メール）

---

## 7.3 リポジトリ層の設計

### 共通方針

- **NamedParameterJdbcTemplate** … `:mailAddress` のように名前で SQL パラメータを渡す。
- **静的 RowMapper** … `ResultSet` の列を Domain の setter にマッピング。

### 設計上の特記事項

| メソッド | 挙動 | 理由 |
|:---|:---|:---|
| `EmployeeRepository#load` | 0 件で `null` | 存在しない ID を業務エラーとして Controller で画面分岐 |
| `EmployeeRepository#update` | id, image **以外** を UPDATE | 画像変更はスコープ外のため |

### SQL を書く層としての心得

- 列名は DB の snake_case（`mail_address`）と Java の camelCase（`mailAddress`）の変換に注意。
- バグの多い箇所: WHERE 条件の typo、UPDATE 対象列の漏れ。

---

## 7.4 「REST API がない」との関係

設計書 1.3 のとおり **REST API / モバイルアプリはスコープ外** です。

| あるもの | ないもの |
|:---|:---|
| ブラウザ向け HTML + フォーム POST | `/api/v1/employees` のような JSON API |
| Controller の public メソッド | OpenAPI 仕様書（本設計書範囲外） |

Postman で JSON API をテストする演習とは **別物** です。本システムの QA は **画面操作 + MockMvc** が中心になります。

---

## 7.5 クラスを追う練習（ログイン）

1. `AdministratorController` … `POST /login` を受ける  
2. `LoginForm` … 入力値  
3. `AdministratorService#login` … 照合ロジック  
4. `AdministratorRepository#findByMailAddress` … SQL  
5. `Administrator` … DB から復元したオブジェクト  
6. 成功時 `HttpSession` に名前を格納  

---

## 専門用語解説

| 用語 | 読み方 | 意味 |
|:---|:---|:---|
| **ドメインオブジェクト** | — | 業務上のデータを表すクラス |
| **Service 層** | — | 業務ルール・トランザクションを実装する層 |
| **Repository 層** | — | DB アクセスを担当する層 |
| **NamedParameterJdbcTemplate** | — | 名前付きパラメータで SQL を実行する Spring のクラス |
| **RowMapper** | — | JDBC の 1 行を Java オブジェクトに変換する処理 |
| **Transactional** | トランザクショナル | トランザクション境界を宣言するアノテーション |
| **LocalDateTime** | — | Java 8 以降の日時型（タイムゾーンなし） |
| **REST API** | レストエーピーアイ | HTTP + JSON などで操作する Web API スタイル |
| **camelCase** | キャメルケース | Java で一般的な命名（mailAddress） |
| **snake_case** | スネークケース | DB で一般的な命名（mail_address） |

---

**前の章:** [06_データベース設計_詳細解説.md](./06_データベース設計_詳細解説.md)  
**次の章:** [08_入力検証仕様_詳細解説.md](./08_入力検証仕様_詳細解説.md)
