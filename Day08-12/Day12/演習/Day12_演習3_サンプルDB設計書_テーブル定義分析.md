# Day 12 演習3：サンプルDB設計書のテーブル定義分析

---

## 使用したプロンプト

```
以下のテーブル定義を分析してください。
@Day08-12/演習用/Day12_演習用_サンプルDB設計書.md 
3.テーブル定義

分析観点：
1. テーブルの目的
2. 主キー（PRIMARY KEY）
3. 外部キー（FOREIGN KEY）と参照先テーブル
4. カラム定義（カラム名、データ型、NOT NULL制約、デフォルト値）
5. インデックス（INDEX）
6. 制約（CHECK制約、UNIQUE制約など）

出力形式：Markdown形式で、各テーブルごとに見出しと箇条書きを使用してください
専門用語は最後に表形式で解説してください。
```

参照元: `../../演習用/Day12_演習用_サンプルDB設計書.md`（§3 テーブル定義、§4 インデックス定義、§5 制約定義）

---

## users（利用者テーブル）

- **1. テーブルの目的**
  - 利用者（社員）のマスタ情報を保持する。

- **2. 主キー（PRIMARY KEY）**
  - `user_id`（VARCHAR(10)）

- **3. 外部キー（FOREIGN KEY）と参照先**
  - なし（本テーブルは参照元として他テーブルから指される）。

- **4. カラム定義**

| カラム名 | データ型 | NOT NULL | デフォルト | 備考 |
|----------|----------|----------|------------|------|
| user_id | VARCHAR(10) | はい | なし | 主キー |
| user_name | VARCHAR(100) | はい | なし | |
| email | VARCHAR(255) | はい | なし | UNIQUE |
| password_hash | VARCHAR(255) | はい | なし | |
| is_active | BOOLEAN | はい | TRUE | |
| created_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |
| updated_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |

- **5. インデックス（INDEX）**
  - `pk_users`：`user_id`（PRIMARY KEY）
  - `uk_users_email`：`email`（UNIQUE、検索用）

- **6. 制約**
  - **UNIQUE**: `email`
  - **CHECK**: テーブル定義上は「特になし」

---

## books（図書テーブル）

- **1. テーブルの目的**
  - 図書マスタ。1冊につき1レコード（同名で複数冊は複数レコード）。

- **2. 主キー（PRIMARY KEY）**
  - `book_id`（VARCHAR(10)）

- **3. 外部キー（FOREIGN KEY）と参照先**
  - `category_id` → `book_categories(category_id)`（**ON DELETE SET NULL**）

- **4. カラム定義**

| カラム名 | データ型 | NOT NULL | デフォルト | 備考 |
|----------|----------|----------|------------|------|
| book_id | VARCHAR(10) | はい | なし | 主キー |
| book_title | VARCHAR(200) | はい | なし | |
| category_id | VARCHAR(10) | いいえ | なし | FK（カテゴリ未設定可） |
| isbn | VARCHAR(13) | いいえ | なし | |
| created_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |
| updated_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |

- **5. インデックス（INDEX）**
  - `pk_books`：`book_id`（PRIMARY KEY）
  - `idx_books_category_id`：`category_id`（NON UNIQUE、カテゴリ検索用）

- **6. 制約**
  - 上記 FK。CHECK はテーブル節に個別記載なし。

---

## book_categories（図書カテゴリテーブル）

- **1. テーブルの目的**
  - 図書の分類（技術書・ビジネス書など）を定義するマスタ。

- **2. 主キー（PRIMARY KEY）**
  - `category_id`（VARCHAR(10)）

- **3. 外部キー（FOREIGN KEY）と参照先**
  - なし（`books` から参照される）。

- **4. カラム定義**

| カラム名 | データ型 | NOT NULL | デフォルト | 備考 |
|----------|----------|----------|------------|------|
| category_id | VARCHAR(10) | はい | なし | 主キー |
| category_name | VARCHAR(50) | はい | なし | |
| created_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |

- **5. インデックス（INDEX）**
  - `pk_book_categories`：`category_id`（PRIMARY KEY）

- **6. 制約**
  - テーブル節に CHECK / UNIQUE の追加記載なし。

---

## lendings（貸出テーブル）

- **1. テーブルの目的**
  - 貸出・返却の履歴。1レコード＝1回の貸出（返却済み含む）。

- **2. 主キー（PRIMARY KEY）**
  - `lend_id`（BIGSERIAL）

- **3. 外部キー（FOREIGN KEY）と参照先**
  - `user_id` → `users(user_id)`（**ON DELETE RESTRICT**）
  - `book_id` → `books(book_id)`（**ON DELETE RESTRICT**）

- **4. カラム定義**

| カラム名 | データ型 | NOT NULL | デフォルト | 備考 |
|----------|----------|----------|------------|------|
| lend_id | BIGSERIAL | はい | （採番） | 主キー |
| user_id | VARCHAR(10) | はい | なし | FK |
| book_id | VARCHAR(10) | はい | なし | FK |
| lend_date | DATE | はい | なし | |
| due_date | DATE | はい | なし | |
| return_date | DATE | いいえ | NULL | 未返却は NULL |
| status | VARCHAR(10) | はい | 'lent' | |
| created_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |
| updated_at | TIMESTAMP WITH TIME ZONE | はい | CURRENT_TIMESTAMP | |

- **5. インデックス（INDEX）**
  - `pk_lendings`：`lend_id`（PRIMARY KEY）
  - `idx_lendings_user_id`：`user_id`（NON UNIQUE、利用者別貸出一覧）
  - `idx_lendings_book_id`：`book_id`（NON UNIQUE、図書別履歴・貸出中判定）
  - `idx_lendings_status`：`status`（NON UNIQUE、貸出中絞り込み）

- **6. 制約**
  - **CHECK**: `status IN ('lent', 'returned')`
  - **ビジネスルール（ドキュメント記載）**: `return_date` が NULL のときは `status = 'lent'`、NOT NULL のときは `status = 'returned'` を想定（DB 制約またはアプリで保証）
  - **設計書 §5 補足**: 同一 `(user_id, book_id)` で `status = 'lent'` は同時に1件のみ（アプリまたは UNIQUE 部分インデックス想定）

---

## 専門用語の解説

| 用語 | 解説 |
|------|------|
| **PRIMARY KEY（主キー）** | 各行を一意に識別する列（または列の組）。重複と NULL を許さない。 |
| **FOREIGN KEY（外部キー）** | 他テーブルの主キー等を参照する列。参照整合性で親子関係を保つ。 |
| **NOT NULL 制約** | その列に NULL を入れられないこと。必須項目を表す。 |
| **DEFAULT（デフォルト値）** | 行挿入時に値を省略したときに自動で入る値（例: `CURRENT_TIMESTAMP`）。 |
| **UNIQUE 制約** | 列の値がテーブル内で重複してはならないこと（NULL の扱いは DB 仕様による）。 |
| **CHECK 制約** | 列の値が満たすべき条件を宣言的に書く（例: 列が特定の集合に属する）。 |
| **INDEX（インデックス）** | 検索・結合を速くするための補助データ構造。PRIMARY KEY / UNIQUE にも付随する。 |
| **ON DELETE RESTRICT** | 親行を削除しようとしたとき、子行が存在すれば削除を拒否する。 |
| **ON DELETE SET NULL** | 親行削除時に、子の外部キー列を NULL にする（NULL 可の列のみ）。 |
| **BIGSERIAL** | PostgreSQL で大きな整数を自動採番する型（実体は bigint + シーケンス）。 |
| **参照整合性** | 外部キーが参照する親の行が存在することを保つ性質。 |
| **マスタ / トランザクション** | マスタは基本情報の参照表、トランザクションは貸出などの履歴・イベントを表す表（本設計では `lendings` が後者）。 |

---

**参照**: `../../演習用/Day12_演習用_サンプルDB設計書.md`
