-- 社内図書貸出システム: スキーマ定義（テーブル・制約・インデックス）
-- 前提: データベース book_lending_db に接続して実行
--
-- 実行例:
--   psql -U postgres -d book_lending_db -f book_lending_db_02_schema.sql

SET client_encoding TO 'UTF8';

-- 以下 DROP は「作り直し」時のみ。空の DB へ初回適用する場合はコメントアウトしてよい。
DROP TABLE IF EXISTS lendings CASCADE;
DROP TABLE IF EXISTS books CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS book_categories CASCADE;

-- 3.3 book_categories（親マスタ先に作成）
CREATE TABLE book_categories (
  category_id   VARCHAR(10)  NOT NULL,
  category_name VARCHAR(50)  NOT NULL,
  created_at      TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_book_categories PRIMARY KEY (category_id)
);

-- 3.1 users
CREATE TABLE users (
  user_id       VARCHAR(10)   NOT NULL,
  user_name     VARCHAR(100)  NOT NULL,
  email         VARCHAR(255)  NOT NULL,
  password_hash VARCHAR(255)  NOT NULL,
  is_active     BOOLEAN       NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_users PRIMARY KEY (user_id),
  CONSTRAINT uk_users_email UNIQUE (email)
);

-- 3.2 books
CREATE TABLE books (
  book_id     VARCHAR(10)   NOT NULL,
  book_title  VARCHAR(200)  NOT NULL,
  category_id VARCHAR(10)   NULL,
  isbn        VARCHAR(13)   NULL,
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_books PRIMARY KEY (book_id),
  CONSTRAINT fk_books_category
    FOREIGN KEY (category_id)
    REFERENCES book_categories (category_id)
    ON DELETE SET NULL
);

CREATE INDEX idx_books_category_id ON books (category_id);

-- 3.4 lendings
CREATE TABLE lendings (
  lend_id     BIGSERIAL     NOT NULL,
  user_id     VARCHAR(10)   NOT NULL,
  book_id     VARCHAR(10)   NOT NULL,
  lend_date   DATE          NOT NULL,
  due_date    DATE          NOT NULL,
  return_date DATE          NULL,
  status      VARCHAR(10)   NOT NULL DEFAULT 'lent',
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_lendings PRIMARY KEY (lend_id),
  CONSTRAINT fk_lendings_user
    FOREIGN KEY (user_id)
    REFERENCES users (user_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_lendings_book
    FOREIGN KEY (book_id)
    REFERENCES books (book_id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_lendings_status
    CHECK (status IN ('lent', 'returned')),
  CONSTRAINT chk_lendings_return_status
    CHECK (
      (return_date IS NULL     AND status = 'lent')
      OR
      (return_date IS NOT NULL AND status = 'returned')
    )
);

CREATE INDEX idx_lendings_user_id ON lendings (user_id);
CREATE INDEX idx_lendings_book_id ON lendings (book_id);
CREATE INDEX idx_lendings_status ON lendings (status);

-- §5 ユーザー定義整合性: 同一 (user_id, book_id) で status = 'lent' は同時に1件のみ
CREATE UNIQUE INDEX uk_lendings_one_open_per_user_book
  ON lendings (user_id, book_id)
  WHERE status = 'lent';
