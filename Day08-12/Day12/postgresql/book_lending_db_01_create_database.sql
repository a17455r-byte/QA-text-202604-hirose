-- 社内図書貸出システム: データベース作成（Day12 演習用サンプルDB設計書に準拠）
-- PostgreSQL 15.x 想定
--
-- 実行例（スーパーユーザーで）:
--   psql -U postgres -f book_lending_db_01_create_database.sql
--
-- 注意: LC_COLLATE/LC_CTYPE は環境により ja_JP.UTF-8 が無い場合があります。
-- その場合は下記の C / C のまま作成するか、利用可能なロケールに変更してください。

CREATE DATABASE book_lending_db
  WITH
  ENCODING 'UTF8'
  LC_COLLATE = 'C'
  LC_CTYPE = 'C'
  TEMPLATE template0;

COMMENT ON DATABASE book_lending_db IS '社内図書の貸出・返却を管理（論理名 book_lending_db / Day12 演習用）';

-- タイムゾーン（設計書: Asia/Tokyo）
ALTER DATABASE book_lending_db SET timezone TO 'Asia/Tokyo';
