# books)

## テーブル情報

| 項目                           | 値                                                                                                   |
|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
| システム名                     |                                                                                                      |
| サブシステム名                 |                                                                                                      |
| スキーマ名                     | public                                                                                               |
| 物理テーブル名                 | books                                                                                                |
| 論理テーブル名                 | books                                                                                                |
| 作成者                         | PC                                                                                                   |
| 作成日                         | 2026/04/17                                                                                           |
| RDBMS                          | PostgreSQL 18.3 (Ubuntu 18.3-1.pgdg24.04+1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, 64-bit 18.3 |



## カラム情報

| No. | 論理名                         | 物理名                         | データ型                       | Not Null | デフォルト           | 備考                           |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|:---------|:---------------------|:-------------------------------|
|   1 | book_id                        | book_id                        | character varying(10)          | Yes (PK) |                      |                                |
|   2 | book_title                     | book_title                     | character varying(200)         | Yes      |                      |                                |
|   3 | category_id                    | category_id                    | character varying(10)          |          |                      |                                |
|   4 | isbn                           | isbn                           | character varying(13)          |          |                      |                                |
|   5 | created_at                     | created_at                     | timestamp(6) with time zone    | Yes      | CURRENT_TIMESTAMP    |                                |
|   6 | updated_at                     | updated_at                     | timestamp(6) with time zone    | Yes      | CURRENT_TIMESTAMP    |                                |



## インデックス情報

| No. | インデックス名                 | カラムリスト                             | ユニーク   | オプション                     | 
|----:|:-------------------------------|:-----------------------------------------|:-----------|:-------------------------------|
|   1 | pk_books                       | book_id                                  | Yes        |                                |
|   2 | idx_books_category_id          | category_id                              |            |                                |



## 制約情報

| No. | 制約名                         | 種類                           | 制約定義                       |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|
|   1 | books_book_id_not_null         | CHECK                          |                                |
|   2 | books_book_title_not_null      | CHECK                          |                                |
|   3 | books_created_at_not_null      | CHECK                          |                                |
|   4 | books_updated_at_not_null      | CHECK                          |                                |
|   5 | pk_books                       | PRIMARY KEY                    | book_id                        |



## 外部キー情報

| No. | 外部キー名                     | カラムリスト                             | 参照先                         | 参照先カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|
|   1 | fk_books_category              | category_id                              | public.book_categories         | category_id                              | SET NULL     |              |



## 外部キー情報(PK側)

| No. | 外部キー名                     | カラムリスト                             | 参照元                         | 参照元カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|
|   1 | fk_lendings_book               | book_id                                  | public.lendings                | book_id                                  | RESTRICT     |              |



## トリガー情報

| No. | トリガー名                     | イベント                                 | タイミング           | 条件                           |
|----:|:-------------------------------|:-----------------------------------------|:---------------------|:-------------------------------|



## RDBMS固有の情報

| No. | プロパティ名                   | プロパティ値                                                                                         |
|----:|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
|   1 | schemaname                     | public                                                                                               |
|   2 | tablename                      | books                                                                                                |
|   3 | tableowner                     | postgres                                                                                             |
|   4 | tablespace                     |                                                                                                      |
|   5 | hasindexes                     | True                                                                                                 |
|   6 | hasrules                       | False                                                                                                |
|   7 | hastriggers                    | True                                                                                                 |
|   8 | rowsecurity                    | False                                                                                                |


