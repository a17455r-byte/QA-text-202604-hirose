# lendings)

## テーブル情報

| 項目                           | 値                                                                                                   |
|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
| システム名                     |                                                                                                      |
| サブシステム名                 |                                                                                                      |
| スキーマ名                     | public                                                                                               |
| 物理テーブル名                 | lendings                                                                                             |
| 論理テーブル名                 | lendings                                                                                             |
| 作成者                         | PC                                                                                                   |
| 作成日                         | 2026/04/17                                                                                           |
| RDBMS                          | PostgreSQL 18.3 (Ubuntu 18.3-1.pgdg24.04+1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, 64-bit 18.3 |



## カラム情報

| No. | 論理名                         | 物理名                         | データ型                       | Not Null | デフォルト           | 備考                           |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|:---------|:---------------------|:-------------------------------|
|   1 | lend_id                        | lend_id                        | bigserial                      | Yes (PK) |                      |                                |
|   2 | user_id                        | user_id                        | character varying(10)          | Yes      |                      |                                |
|   3 | book_id                        | book_id                        | character varying(10)          | Yes      |                      |                                |
|   4 | lend_date                      | lend_date                      | date                           | Yes      |                      |                                |
|   5 | due_date                       | due_date                       | date                           | Yes      |                      |                                |
|   6 | return_date                    | return_date                    | date                           |          |                      |                                |
|   7 | status                         | status                         | character varying(10)          | Yes      | 'lent'               |                                |
|   8 | created_at                     | created_at                     | timestamp(6) with time zone    | Yes      | CURRENT_TIMESTAMP    |                                |
|   9 | updated_at                     | updated_at                     | timestamp(6) with time zone    | Yes      | CURRENT_TIMESTAMP    |                                |



## インデックス情報

| No. | インデックス名                 | カラムリスト                             | ユニーク   | オプション                     | 
|----:|:-------------------------------|:-----------------------------------------|:-----------|:-------------------------------|
|   1 | pk_lendings                    | lend_id                                  | Yes        |                                |
|   2 | idx_lendings_book_id           | book_id                                  |            |                                |
|   3 | idx_lendings_status            | status                                   |            |                                |
|   4 | idx_lendings_user_id           | user_id                                  |            |                                |
|   5 | uk_lendings_one_open_per_user_book | user_id,book_id                          | Yes        |                                |



## 制約情報

| No. | 制約名                         | 種類                           | 制約定義                       |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|
|   1 | chk_lendings_return_status     | CHECK                          | ((((return_date IS NULL) AND ((status)::text = 'lent'::text)) OR ((return_date IS NOT NULL) AND ((status)::text = 'returned'::text)))) |
|   2 | chk_lendings_status            | CHECK                          | (((status)::text = ANY ((ARRAY['lent'::character varying, 'returned'::character varying])::text[]))) |
|   3 | lendings_book_id_not_null      | CHECK                          |                                |
|   4 | lendings_created_at_not_null   | CHECK                          |                                |
|   5 | lendings_due_date_not_null     | CHECK                          |                                |
|   6 | lendings_lend_date_not_null    | CHECK                          |                                |
|   7 | lendings_lend_id_not_null      | CHECK                          |                                |
|   8 | lendings_status_not_null       | CHECK                          |                                |
|   9 | lendings_updated_at_not_null   | CHECK                          |                                |
|  10 | lendings_user_id_not_null      | CHECK                          |                                |
|  11 | pk_lendings                    | PRIMARY KEY                    | lend_id                        |



## 外部キー情報

| No. | 外部キー名                     | カラムリスト                             | 参照先                         | 参照先カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|
|   1 | fk_lendings_book               | book_id                                  | public.books                   | book_id                                  | RESTRICT     |              |
|   2 | fk_lendings_user               | user_id                                  | public.users                   | user_id                                  | RESTRICT     |              |



## 外部キー情報(PK側)

| No. | 外部キー名                     | カラムリスト                             | 参照元                         | 参照元カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|



## トリガー情報

| No. | トリガー名                     | イベント                                 | タイミング           | 条件                           |
|----:|:-------------------------------|:-----------------------------------------|:---------------------|:-------------------------------|



## RDBMS固有の情報

| No. | プロパティ名                   | プロパティ値                                                                                         |
|----:|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
|   1 | schemaname                     | public                                                                                               |
|   2 | tablename                      | lendings                                                                                             |
|   3 | tableowner                     | postgres                                                                                             |
|   4 | tablespace                     |                                                                                                      |
|   5 | hasindexes                     | True                                                                                                 |
|   6 | hasrules                       | False                                                                                                |
|   7 | hastriggers                    | True                                                                                                 |
|   8 | rowsecurity                    | False                                                                                                |


