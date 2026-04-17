# Day 12 演習1：サンプルDB設計書の分析

GitHub [Issue #24](https://github.com/BrexaSolvia/QA-text-202604-hirose/issues/24) 対応成果物。

---

## 使用したプロンプト

```
あなたは経験豊富なQAエンジニアです。
以下のDB設計書を分析してください。

[ここに 演習用/Day12_演習用_サンプルDB設計書.md の内容を貼り付け]

分析観点：
1. データベース概要（データベースの種類、文字コード、タイムゾーン）
2. テーブル構成（主要なテーブル、テーブル数）
3. テーブル間の関係性（1対1、1対多、多対多）
4. 主キーと外部キー（各テーブルの主キー、外部キー）
5. データ型と制約（各カラムのデータ型、NOT NULL制約など）
6. テスト設計への示唆（データ整合性テストの観点）

出力形式：Markdown形式で、各観点ごとに見出しと箇条書きを使用してください
```

※ 分析対象として `../../演習用/Day12_演習用_サンプルDB設計書.md` の全文を入力した想定で回答を作成しています。

---

## 1. データベース概要

- **データベース種類**: PostgreSQL 15.x（リレーショナルDB）
- **文字コード**: UTF-8
- **照合順序**: ja_JP.UTF-8（日本語向け）
- **タイムゾーン**: Asia/Tokyo（JST）
- **論理DB名**: `book_lending_db`
- **目的**: 社内図書の貸出・返却を管理する

---

## 2. テーブル構成

- **テーブル数**: 4（`users`, `books`, `book_categories`, `lendings`）
- **主要テーブルと役割**
  - **users**: 利用者（社員）マスタ
  - **book_categories**: 図書カテゴリマスタ
  - **books**: 図書マスタ（1冊＝1レコード）
  - **lendings**: 貸出・返却のトランザクション履歴（1回の貸出＝1レコード）

※ ER図コメントに **users** と **user_roles** の多対多が言及されているが、本ドキュメントのテーブル定義に `user_roles` は含まれず、定義済みは上記4テーブルのみ。

---

## 3. テーブル間の関係性

| 関係 | 多重度 | 説明 |
|------|--------|------|
| users ↔ lendings | **1 : N** | 1人の利用者が複数の貸出記録を持つ |
| books ↔ lendings | **1 : N** | 1冊の図書が複数回貸出される |
| book_categories ↔ books | **1 : N** | 1カテゴリに複数図書（`category_id` が NULL の図書もあり得る） |

- **1対1**: 本設計の主要4テーブル間では明示されていない
- **多対多**: ドキュメント上は users–roles が N:M として言及があるが、中間テーブルは未掲載

---

## 4. 主キーと外部キー

### 主キー（PRIMARY KEY）

| テーブル | 主キー | 備考 |
|----------|--------|------|
| users | `user_id` | VARCHAR(10) |
| book_categories | `category_id` | VARCHAR(10) |
| books | `book_id` | VARCHAR(10) |
| lendings | `lend_id` | BIGSERIAL（自動採番） |

### 外部キー（FOREIGN KEY）

| テーブル | カラム | 参照先 | 削除時 |
|----------|--------|--------|--------|
| books | `category_id` | book_categories(`category_id`) | ON DELETE SET NULL |
| lendings | `user_id` | users(`user_id`) | ON DELETE RESTRICT |
| lendings | `book_id` | books(`book_id`) | ON DELETE RESTRICT |

### その他の識別・一意制約

- **users.email**: UNIQUE（ログイン兼連絡用の一意性）

---

## 5. データ型と制約

### 代表的なデータ型

- **識別子**: `VARCHAR(10)`（ユーザー・図書・カテゴリ）、`BIGSERIAL`（貸出ID）
- **名称・テキスト**: `VARCHAR` 各種（100〜255）
- **真偽**: `BOOLEAN`（`is_active`）
- **日付・日時**: `DATE`（貸出日・期限・返却日）、`TIMESTAMP WITH TIME ZONE`（作成・更新）

### NOT NULL とデフォルト

- 主キー・必須業務カラムは原則 NOT NULL
- `books.category_id`, `lendings.return_date` は NULL 可（未分類・未返却）
- `users` / `books` / `lendings` の `created_at` / `updated_at` は `CURRENT_TIMESTAMP` をデフォルトに想定

### チェック・ビジネスルール（ドキュメント記載）

- **lendings.status**: `'lent'` または `'returned'` のみ
- **返却とステータス**: `return_date` が NULL なら `lent`、NOT NULL なら `returned` と整合させる想定
- **同時貸出**: 同一 `(user_id, book_id)` で `status = 'lent'` は同時に1件のみ（アプリまたは部分UNIQUEインデックスで保証想定）

---

## 6. テスト設計への示唆（データ整合性テストの観点）

### 参照整合性

- 存在しない `user_id` / `book_id` で貸出レコードが作成されないこと
- カテゴリ削除時、`books.category_id` が SET NULL になること（子の孤児化を許容するポリシーとの整合）
- 利用者・図書の削除が RESTRICT により、関連貸出があると阻まれること

### 実体・ドメイン整合性

- 主キー・UNIQUE（email）の重複拒否
- `status` および日付・タイムスタンプの境界値（期限・返却日の前後関係などは仕様・実装に合わせて確認）

### ユーザー定義整合性

- 貸出中レコードの一意性（同一ユーザー・同一図書で複数 `lent` がないこと）
- `return_date` と `status` の組み合わせルール

### 非機能・運用

- インデックス（`user_id`, `book_id`, `status`）が想定クエリ（一覧・貸出中絞り込み）と一致しているか負荷試験・説明レビューで確認

---

**参照**: `../../演習用/Day12_演習用_サンプルDB設計書.md`
