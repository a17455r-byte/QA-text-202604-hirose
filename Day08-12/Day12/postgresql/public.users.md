# users)

## テーブル情報

| 項目                           | 値                                                                                                   |
|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
| システム名                     |                                                                                                      |
| サブシステム名                 |                                                                                                      |
| スキーマ名                     | public                                                                                               |
| 物理テーブル名                 | users                                                                                                |
| 論理テーブル名                 | users                                                                                                |
| 作成者                         | PC                                                                                                   |
| 作成日                         | 2026/04/17                                                                                           |
| RDBMS                          | PostgreSQL 18.3 (Ubuntu 18.3-1.pgdg24.04+1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, 64-bit 18.3 |



## カラム情報

| No. | 論理名                         | 物理名                         | データ型                       | Not Null | デフォルト           | 備考                           |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|:---------|:---------------------|:-------------------------------|
|   1 | user_id                        | user_id                        | character varying(10)          | Yes (PK) |                      |                                |
|   2 | user_name                      | user_name                      | character varying(100)         | Yes      |                      |                                |
|   3 | email                          | email                          | character varying(255)         | Yes      |                      |                                |
|   4 | password_hash                  | password_hash                  | character varying(255)         | Yes      |                      |                                |
|   5 | is_active                      | is_active                      | boolean                        | Yes      | true                 |                                |
|   6 | created_at                     | created_at                     | timestamp(6) with time zone    | Yes      | CURRENT_TIMESTAMP    |                                |
|   7 | updated_at                     | updated_at                     | timestamp(6) with time zone    | Yes      | CURRENT_TIMESTAMP    |                                |



## インデックス情報

| No. | インデックス名                 | カラムリスト                             | ユニーク   | オプション                     | 
|----:|:-------------------------------|:-----------------------------------------|:-----------|:-------------------------------|
|   1 | pk_users                       | user_id                                  | Yes        |                                |
|   2 | uk_users_email                 | email                                    | 制約       |                                |



## 制約情報

| No. | 制約名                         | 種類                           | 制約定義                       |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|
|   1 | users_created_at_not_null      | CHECK                          |                                |
|   2 | users_email_not_null           | CHECK                          |                                |
|   3 | users_is_active_not_null       | CHECK                          |                                |
|   4 | users_password_hash_not_null   | CHECK                          |                                |
|   5 | users_updated_at_not_null      | CHECK                          |                                |
|   6 | users_user_id_not_null         | CHECK                          |                                |
|   7 | users_user_name_not_null       | CHECK                          |                                |
|   8 | pk_users                       | PRIMARY KEY                    | user_id                        |
|   9 | uk_users_email                 | UNIQUE                         | email                          |



## 外部キー情報

| No. | 外部キー名                     | カラムリスト                             | 参照先                         | 参照先カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|



## 外部キー情報(PK側)

| No. | 外部キー名                     | カラムリスト                             | 参照元                         | 参照元カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|
|   1 | fk_lendings_user               | user_id                                  | public.lendings                | user_id                                  | RESTRICT     |              |



## トリガー情報

| No. | トリガー名                     | イベント                                 | タイミング           | 条件                           |
|----:|:-------------------------------|:-----------------------------------------|:---------------------|:-------------------------------|



## RDBMS固有の情報

| No. | プロパティ名                   | プロパティ値                                                                                         |
|----:|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
|   1 | schemaname                     | public                                                                                               |
|   2 | tablename                      | users                                                                                                |
|   3 | tableowner                     | postgres                                                                                             |
|   4 | tablespace                     |                                                                                                      |
|   5 | hasindexes                     | True                                                                                                 |
|   6 | hasrules                       | False                                                                                                |
|   7 | hastriggers                    | True                                                                                                 |
|   8 | rowsecurity                    | False                                                                                                |


