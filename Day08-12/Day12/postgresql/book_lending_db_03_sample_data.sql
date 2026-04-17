-- 社内図書貸出システム: サンプルデータ（演習用）
-- 前提: book_lending_db に接続し、book_lending_db_02_schema.sql 適用済み
--
-- 実行例:
--   psql -U postgres -d book_lending_db -f book_lending_db_03_sample_data.sql
--
-- 注意: 既存データを削除してから投入します（TRUNCATE）。本番では使わないこと。

SET client_encoding TO 'UTF8';

BEGIN;

TRUNCATE lendings, books, users, book_categories RESTART IDENTITY CASCADE;

-- 3.3 図書カテゴリ
INSERT INTO book_categories (category_id, category_name) VALUES
  ('CAT001', '技術書'),
  ('CAT002', 'ビジネス書');

-- 3.1 利用者（password_hash はダミー文字列）
INSERT INTO users (user_id, user_name, email, password_hash, is_active) VALUES
  ('U001', '山田太郎', 'yamada@example.com', '$2b$12$dummySampleHashDoNotUseInProductionxxxxxxxx', TRUE),
  ('U002', '佐藤花子', 'sato@example.com',   '$2b$12$dummySampleHashDoNotUseInProductionxxxxxxxx', TRUE),
  ('U003', '使用停止ユーザー', 'inactive@example.com', '$2b$12$dummySampleHashDoNotUseInProductionxxxxxxxx', FALSE);

-- 3.2 図書（1冊はカテゴリ未設定で NULL）
INSERT INTO books (book_id, book_title, category_id, isbn) VALUES
  ('B001', 'ソフトウェアテストの基礎', 'CAT001', '9784003121021'),
  ('B002', 'PostgreSQL入門 第3版',      'CAT001', '9784798160019'),
  ('B003', 'マネジメントの基本',        'CAT002', NULL),
  ('B004', '社内手順書（冊子）',        NULL,     NULL);

-- 3.4 貸出履歴
-- 制約: return_date NULL ⇔ status='lent' / return_date あり ⇔ status='returned'
-- 期限: due_date = lend_date + 14日（設計書の想定に合わせる）

INSERT INTO lendings (user_id, book_id, lend_date, due_date, return_date, status) VALUES
  -- 返却済み（過去）
  ('U001', 'B001', DATE '2025-06-01', DATE '2025-06-15', DATE '2025-06-10', 'returned'),
  ('U002', 'B001', DATE '2025-09-01', DATE '2025-09-15', DATE '2025-09-14', 'returned'),
  ('U001', 'B003', DATE '2025-11-01', DATE '2025-11-15', DATE '2025-11-20', 'returned'),
  -- 貸出中（同一 user+book の「開いている」貸出は設計上1件まで）
  ('U001', 'B002', DATE '2026-04-01', DATE '2026-04-15', NULL, 'lent'),
  ('U002', 'B003', DATE '2026-04-10', DATE '2026-04-24', NULL, 'lent');

COMMIT;

-- 確認用（任意）
-- SELECT 'book_categories' AS tbl, count(*) FROM book_categories
-- UNION ALL SELECT 'users', count(*) FROM users
-- UNION ALL SELECT 'books', count(*) FROM books
-- UNION ALL SELECT 'lendings', count(*) FROM lendings;
