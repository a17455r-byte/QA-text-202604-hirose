# users

## テーブル情報

| 項目                           | 値                                                                                                   |
|:-------------------------------|:-----------------------------------------------------------------------------------------------------|
| システム名                     |                                                                                                      |
| サブシステム名                 |                                                                                                      |
| スキーマ名                     | public                                                                                               |
| 物理テーブル名                 | users                                                                                                |
| 論理テーブル名                 |                                                                                                      |
| 作成者                         | user                                                                                                 |
| 作成日                         | 2025/12/17                                                                                           |
| RDBMS                          | PostgreSQL 18.0 (Ubuntu 18.0-1.pgdg24.04+3) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04) 13.3.0, 64-bit 18.0 |



## カラム情報

| No. | 論理名                         | 物理名                         | データ型                       | Not Null | デフォルト           | 備考                           |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|:---------|:---------------------|:-------------------------------|
|   1 |                                | id                             | serial                         | Yes (PK) |                      |                                |
|   2 |                                | name                           | character varying(100)         | Yes      |                      |                                |
|   3 |                                | email                          | character varying(100)         | Yes      |                      |                                |
|   4 |                                | password                       | text                           | Yes      |                      |                                |
|   5 |                                | zipcode                        | character varying(8)           | Yes      |                      |                                |
|   6 |                                | address                        | character varying(200)         | Yes      |                      |                                |
|   7 |                                | telephone                      | character varying(15)          | Yes      |                      |                                |
|   8 |                                | deleted                        | boolean                        | Yes      | false                |                                |
|   9 |                                | created_at                     | timestamp(6) without time zone | Yes      | CURRENT_TIMESTAMP    |                                |
|  10 |                                | updated_at                     | timestamp(6) without time zone | Yes      | CURRENT_TIMESTAMP    |                                |



## インデックス情報

| No. | インデックス名                 | カラムリスト                             | ユニーク   | オプション                     | 
|----:|:-------------------------------|:-----------------------------------------|:-----------|:-------------------------------|
|   1 | users_pkey                     | id                                       | Yes        |                                |
|   2 | users_email_key                | email                                    | 制約       |                                |



## 制約情報

| No. | 制約名                         | 種類                           | 制約定義                       |
|----:|:-------------------------------|:-------------------------------|:-------------------------------|
|   1 | users_address_not_null         | CHECK                          |                                |
|   2 | users_created_at_not_null      | CHECK                          |                                |
|   3 | users_deleted_not_null         | CHECK                          |                                |
|   4 | users_email_not_null           | CHECK                          |                                |
|   5 | users_id_not_null              | CHECK                          |                                |
|   6 | users_name_not_null            | CHECK                          |                                |
|   7 | users_password_not_null        | CHECK                          |                                |
|   8 | users_telephone_not_null       | CHECK                          |                                |
|   9 | users_updated_at_not_null      | CHECK                          |                                |
|  10 | users_zipcode_not_null         | CHECK                          |                                |
|  11 | users_pkey                     | PRIMARY KEY                    | id                             |
|  12 | users_email_key                | UNIQUE                         | email                          |



## 外部キー情報

| No. | 外部キー名                     | カラムリスト                             | 参照先                         | 参照先カラムリスト                       | ON DELETE    | ON UPDATE    |
|----:|:-------------------------------|:-----------------------------------------|:-------------------------------|:-----------------------------------------|:-------------|:-------------|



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
|   2 | tablename                      | users                                                                                                |
|   3 | tableowner                     | postgres                                                                                             |
|   4 | tablespace                     |                                                                                                      |
|   5 | hasindexes                     | True                                                                                                 |
|   6 | hasrules                       | False                                                                                                |
|   7 | hastriggers                    | False                                                                                                |
|   8 | rowsecurity                    | False                                                                                                |


