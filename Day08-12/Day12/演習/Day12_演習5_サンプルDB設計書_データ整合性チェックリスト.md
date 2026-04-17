# Day 12 演習5：サンプルDB設計書のデータ整合性チェックリスト（テスト実行可能）

---

## 使用したプロンプト

```
@Day08-12/演習用/Day12_演習用_サンプルDB設計書.md 
上記のデータ整合性の観点を、テスト実行可能なチェックリスト形式で整理してください。

チェックリスト形式：
- チェック項目
- 確認方法
- 期待値
- 優先度（高・中・低）

出力形式：Markdownの表形式で、以下の列を含めてください：
- チェックID
- チェック項目
- 確認方法
- 期待値
- 優先度

表を用いても構いません。
最後に専門用語の解説を表形式をつけてください
```

参照元: `../../演習用/Day12_演習用_サンプルDB設計書.md`、`Day12_演習4_サンプルDB設計書_データ整合性観点洗い出し.md`

---

## データ整合性チェックリスト

| チェックID | チェック項目 | 確認方法 | 期待値 | 優先度 |
|------------|--------------|----------|--------|--------|
| DI-001 | 主キー `users.user_id` の一意性 | 同一 `user_id` で users に INSERT を2回試行（SQL または API） | 2回目は PK 違反で拒否される、または仕様どおりのエラー | 高 |
| DI-002 | 主キー `books.book_id` の一意性 | 同一 `book_id` で books に重複 INSERT | 拒否または仕様どおりのエラー | 高 |
| DI-003 | 主キー `book_categories.category_id` の一意性 | 同一 `category_id` で重複 INSERT | 拒否または仕様どおりのエラー | 高 |
| DI-004 | 主キー `lendings.lend_id` の一意性 | 手動指定で同一 `lend_id` を重複挿入できる経路がある場合に試行 | 拒否または採番で重複しない | 中 |
| DI-005 | 主キー列の NULL 禁止（全テーブル） | 各テーブルで PK 列に NULL を指定して INSERT | 拒否される | 高 |
| DI-006 | 外部キー `lendings.user_id` → `users` | 存在しない `user_id` で lendings に INSERT | 参照整合性エラーで拒否 | 高 |
| DI-007 | 外部キー `lendings.book_id` → `books` | 存在しない `book_id` で lendings に INSERT | 参照整合性エラーで拒否 | 高 |
| DI-008 | 外部キー `books.category_id` → `book_categories` | 存在しない `category_id` で books に INSERT（NULL 以外） | 参照整合性エラーで拒否 | 高 |
| DI-009 | `books.category_id` の NULL 許可 | `category_id` を NULL で books に INSERT | 成功し、カテゴリ未設定の図書として登録できる | 中 |
| DI-010 | `lendings.user_id` / `book_id` の NOT NULL | いずれかを NULL で lendings に INSERT | 拒否される | 高 |
| DI-011 | 親 `users` 削除時（ON DELETE RESTRICT） | 該当 user に紐づく lendings が存在する状態で users を DELETE | 削除が拒否される、または仕様どおりのエラー | 高 |
| DI-012 | 親 `books` 削除時（ON DELETE RESTRICT） | 該当 book に紐づく lendings が存在する状態で books を DELETE | 削除が拒否される、または仕様どおりのエラー | 高 |
| DI-013 | 親 `book_categories` 削除時（ON DELETE SET NULL） | `category_id` を参照する books が存在する状態でカテゴリを DELETE | 該当 books の `category_id` が NULL になる、または仕様どおり | 高 |
| DI-014 | UNIQUE `users.email` | 同一 email で users に2件 INSERT | 2件目が拒否または仕様どおりのエラー | 高 |
| DI-015 | CHECK `lendings.status` | `status` に `'lent'` / `'returned'` 以外を INSERT/UPDATE | 拒否される（CHECK またはアプリ） | 高 |
| DI-016 | 返却日とステータスの整合 | `return_date` を NULL かつ `status='returned'` で更新、またはその逆の不整合パターン | 仕様どおり拒否・補正される（DB 制約またはアプリ） | 高 |
| DI-017 | NOT NULL 必須列の欠落 | 各テーブルで NOT NULL 列を省略して INSERT | 拒否またはデフォルトが入る（デフォルト定義列のみ） | 中 |
| DI-018 | デフォルト `is_active` | users 挿入時に `is_active` を省略 | TRUE が入る | 中 |
| DI-019 | デフォルト `lendings.status` | 仕様で省略可能な場合に INSERT | `'lent'` が入る（省略不可なら手動指定で一致） | 中 |
| DI-020 | デフォルト `created_at` / `updated_at` | 該当列を省略して INSERT | `CURRENT_TIMESTAMP` 相当の時刻が入る | 中 |
| DI-021 | 文字列桁数（VARCHAR）超過 | 各 VARCHAR の最大桁を超える文字列を INSERT/UPDATE | 拒否または切り詰め（仕様書のポリシーに一致） | 中 |
| DI-022 | ビジネスルール：貸出期限 `due_date` | `due_date` が `lend_date` +14 日であること（仕様どおりのタイムゾーン） | アプリまたはトリガーで一致する、または不整合は拒否 | 高 |
| DI-023 | ビジネスルール：同時貸出1件 | 同一 `(user_id, book_id)` で `status='lent'` が2件存在しないこと | 2件目の貸出が拒否、または部分 UNIQUE インデックスで拒否 | 高 |
| DI-024 | カスタム：ISBN（任意） | 不正な ISBN 形式を INSERT（仕様で形式チェックする場合） | 拒否または警告（仕様どおり） | 低 |
| DI-025 | カスタム：ログイン可否 `is_active` | `is_active=FALSE` のユーザーでログイン試行 | ログイン不可（説明文どおり） | 中 |
| DI-026 | ドキュメント記載 ID 形式（半角英数字） | `user_id` / `book_id` に記号・全角を含めて登録（アプリ経由） | 仕様どおり拒否または正規化 | 低 |

---

## 専門用語の解説

| 用語 | 解説 |
|------|------|
| **実体整合性** | 各行が主キーで一意に識別され、主キーに NULL が入らないこと。 |
| **参照整合性** | 外部キーが参照する親行が存在すること。削除・更新時のルール（RESTRICT 等）と一体。 |
| **ドメイン整合性** | 各列の値がデータ型・NOT NULL・CHECK・UNIQUE・デフォルトなど、定義された範囲に収まること。 |
| **ユーザー定義整合性** | アプリのビジネスルール（貸出期限・同時貸出禁止など）で満たすべき整合性。 |
| **PRIMARY KEY（主キー）** | テーブル内で行を一意に識別する列。NULL 不可・重複不可。 |
| **FOREIGN KEY（外部キー）** | 他テーブルの主キー等を参照する列。親子関係と削除時動作を定義する。 |
| **NOT NULL 制約** | 列に NULL を入れられないこと。 |
| **UNIQUE 制約** | 列値の重複を禁止（NULL の重複可否は DB 仕様による）。 |
| **CHECK 制約** | 列が満たすべき条件を宣言的に記述（例: 列が特定の2値のみ）。 |
| **ON DELETE RESTRICT** | 子行が存在する親行の削除を拒否する。 |
| **ON DELETE SET NULL** | 親削除時に子の外部キー列を NULL にする（NULL 可の列のみ）。 |
| **参照整合性エラー** | 存在しない親キーを参照する操作などが DB で拒否されること。 |
| **部分 UNIQUE インデックス** | 条件を付けた UNIQUE（例: `status='lent'` の行のみ対象）。同時貸出1件ルールに使う想定。 |

---

**備考**: 実装が DB 制約中心かアプリ中心かで「確認方法」は SQL 直接試行・API テスト・E2E に読み替えてください。未実装の制約は期待値を「要確認」としチケット化するとよいです。
