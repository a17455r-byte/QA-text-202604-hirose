# 社内図書貸出システム DB設計書（演習用サンプル）

本ドキュメントは、社内図書貸出システムのDB設計書の抜粋です。Day 12「DB設計書の読解」演習1・2・3・4用サンプルとして使用します。Day11_演習用_サンプル機能仕様書.md および Day11_演習用_サンプルAPI設計.md と同一システムのDB設計です。

---

## 1. データベース概要

| 項目 | 内容 |
|------|------|
| データベース種類 | PostgreSQL 15.x |
| 文字コード | UTF-8 |
| 照合順序 | ja_JP.UTF-8（日本語対応） |
| タイムゾーン | Asia/Tokyo (JST) |
| 論理DB名 | book_lending_db |
| 説明 | 社内図書の貸出・返却を管理するためのリレーショナルデータベース |

---

## 2. ER図（テーブル間の関係）

```
[users] 1 ----< [lendings] >---- 1 [books]
   |                                    |
   | 1                                1 |
   v                                    v
[user_roles]                    [book_categories]
（ユーザー : ロール = N : M のため中間テーブル user_role_link を想定する場合は別途定義）
```

**関係の要約**:
- **users** と **lendings**: 1対多（1人の利用者が複数件の貸出記録を持つ）
- **books** と **lendings**: 1対多（1冊の図書が複数回貸出される）
- **books** と **book_categories**: 多対1（1カテゴリに複数図書が属する）

---

## 3. テーブル定義

### 3.1 users（利用者テーブル）

利用者（社員）のマスタ情報を保持する。

| No | カラム名 | 論理名 | データ型 | 桁数 | NULL | デフォルト | 説明 |
|----|----------|--------|----------|------|------|------------|------|
| 1 | user_id | 利用者ID | VARCHAR | 10 | NOT NULL | - | 主キー。半角英数字。 |
| 2 | user_name | 利用者名 | VARCHAR | 100 | NOT NULL | - | 表示名。 |
| 3 | email | メールアドレス | VARCHAR | 255 | NOT NULL | - | ログイン兼連絡用。UNIQUE。 |
| 4 | password_hash | パスワードハッシュ | VARCHAR | 255 | NOT NULL | - | ハッシュ化済みパスワード。 |
| 5 | is_active | 有効フラグ | BOOLEAN | - | NOT NULL | TRUE | FALSEの場合はログイン不可。 |
| 6 | created_at | 登録日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード作成日時。 |
| 7 | updated_at | 更新日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード更新日時。 |

- **主キー**: user_id
- **UNIQUE制約**: email
- **チェック制約**: 特になし

---

### 3.2 books（図書テーブル）

図書マスタ。1冊ごとに1レコード（同一書名で複数冊ある場合は複数レコード）。

| No | カラム名 | 論理名 | データ型 | 桁数 | NULL | デフォルト | 説明 |
|----|----------|--------|----------|------|------|------------|------|
| 1 | book_id | 図書ID | VARCHAR | 10 | NOT NULL | - | 主キー。半角英数字。 |
| 2 | book_title | 図書名 | VARCHAR | 200 | NOT NULL | - | タイトル。 |
| 3 | category_id | カテゴリID | VARCHAR | 10 | NULL | - | 外部キー。book_categories.category_id を参照。 |
| 4 | isbn | ISBN | VARCHAR | 13 | NULL | - | 国際標準図書番号。 |
| 5 | created_at | 登録日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード作成日時。 |
| 6 | updated_at | 更新日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード更新日時。 |

- **主キー**: book_id
- **外部キー**: category_id → book_categories(category_id)（ON DELETE SET NULL）

---

### 3.3 book_categories（図書カテゴリテーブル）

図書の分類（技術書・ビジネス書など）を定義するマスタ。

| No | カラム名 | 論理名 | データ型 | 桁数 | NULL | デフォルト | 説明 |
|----|----------|--------|----------|------|------|------------|------|
| 1 | category_id | カテゴリID | VARCHAR | 10 | NOT NULL | - | 主キー。 |
| 2 | category_name | カテゴリ名 | VARCHAR | 50 | NOT NULL | - | 表示名。 |
| 3 | created_at | 登録日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード作成日時。 |

- **主キー**: category_id

---

### 3.4 lendings（貸出テーブル）

貸出・返却の履歴。1レコード＝1回の貸出（返却済み含む）。

| No | カラム名 | 論理名 | データ型 | 桁数 | NULL | デフォルト | 説明 |
|----|----------|--------|----------|------|------|------------|------|
| 1 | lend_id | 貸出ID | BIGSERIAL | - | NOT NULL | - | 主キー。システム採番。 |
| 2 | user_id | 利用者ID | VARCHAR | 10 | NOT NULL | - | 外部キー。users.user_id を参照。 |
| 3 | book_id | 図書ID | VARCHAR | 10 | NOT NULL | - | 外部キー。books.book_id を参照。 |
| 4 | lend_date | 貸出日 | DATE | - | NOT NULL | - | 貸出した日。 |
| 5 | due_date | 返却期限日 | DATE | - | NOT NULL | - | 貸出日+14日を想定。 |
| 6 | return_date | 返却日 | DATE | NULL | NULL | - | 返却した日。未返却の場合はNULL。 |
| 7 | status | ステータス | VARCHAR | 10 | NOT NULL | 'lent' | 'lent'=貸出中, 'returned'=返却済み。 |
| 8 | created_at | 登録日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード作成日時。 |
| 9 | updated_at | 更新日時 | TIMESTAMP WITH TIME ZONE | - | NOT NULL | CURRENT_TIMESTAMP | レコード更新日時。 |

- **主キー**: lend_id
- **外部キー**: user_id → users(user_id)（ON DELETE RESTRICT）
- **外部キー**: book_id → books(book_id)（ON DELETE RESTRICT）
- **チェック制約**: status IN ('lent', 'returned')
- **チェック制約**: return_date が NULL のときは status = 'lent'、return_date が NOT NULL のときは status = 'returned' とするビジネスルールを想定（ドキュメント上で明示、実装で制約またはアプリで保証）

---

## 4. インデックス定義

| テーブル名 | インデックス名 | カラム | 種別 | 説明 |
|------------|----------------|--------|------|------|
| users | pk_users | user_id | PRIMARY KEY | 主キー |
| users | uk_users_email | email | UNIQUE | メールアドレス一意・検索用 |
| books | pk_books | book_id | PRIMARY KEY | 主キー |
| books | idx_books_category_id | category_id | NON UNIQUE | カテゴリ検索用 |
| book_categories | pk_book_categories | category_id | PRIMARY KEY | 主キー |
| lendings | pk_lendings | lend_id | PRIMARY KEY | 主キー |
| lendings | idx_lendings_user_id | user_id | NON UNIQUE | 利用者別貸出一覧取得用 |
| lendings | idx_lendings_book_id | book_id | NON UNIQUE | 図書別貸出履歴・貸出中判定用 |
| lendings | idx_lendings_status | status | NON UNIQUE | 貸出中一覧の絞り込み用 |

---

## 5. 制約定義（補足）

- **参照整合性**: 上記のとおり、lendings.user_id → users.user_id、lendings.book_id → books.book_id、books.category_id → book_categories.category_id を定義する。
- **実体整合性**: 各テーブルの主キーは一意・NOT NULL。
- **ドメイン整合性**: status は 'lent' または 'returned' に限定。日付型は DATE/TIMESTAMP で範囲はDBの規定に従う。
- **ユーザー定義整合性（ビジネスルール）**: 同一 (user_id, book_id) で status = 'lent' のレコードは同時に1件のみ（1人1冊ずつ同時貸出）。アプリケーション層またはUNIQUE部分インデックスで保証する想定。

---

**想定用途**: Day 12 演習1「DB設計の分析」、演習2「ER図の可視化」、演習3「テーブル定義の分析」、演習4「データ整合性の観点洗い出し」用。Day11_演習用_サンプル機能仕様書.md・Day11_演習用_サンプルAPI設計.md と同一システムのDB設計です。
