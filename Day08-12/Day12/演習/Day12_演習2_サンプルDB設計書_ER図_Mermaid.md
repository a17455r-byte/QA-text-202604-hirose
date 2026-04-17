# Day 12 演習2：サンプルDB設計書の ER 図（Mermaid）

---

## 使用したプロンプト

```
@Day08-12/演習用/Day12_演習用_サンプルDB設計書.md 上記のDB設計書のER図を、Mermaid記法の図で表現してください。
各テーブル間の関係性（1対1、1対多、多対多）も明確にしてください
```

---

## Mermaid ER 図

参照元: `../../演習用/Day12_演習用_サンプルDB設計書.md`

```mermaid
erDiagram
    users {
        varchar user_id PK
        varchar user_name
        varchar email UK
        boolean is_active
    }

    book_categories {
        varchar category_id PK
        varchar category_name
    }

    books {
        varchar book_id PK
        varchar book_title
        varchar category_id FK
    }

    lendings {
        bigint lend_id PK
        varchar user_id FK
        varchar book_id FK
        date lend_date
        date due_date
        date return_date
        varchar status
    }

    users ||--o{ lendings : "1人が複数貸出"
    books ||--o{ lendings : "1冊が複数回貸出"
    book_categories ||--o{ books : "1カテゴリに複数図書"
```

※ Mermaid の `erDiagram` では、上記の `||--o{` が **1側（ちょうど1）から多側（0以上）** への関係を表します。

---

## テーブル間の関係性の整理

本設計書の**テーブル定義に含まれる4テーブル**（`users`, `book_categories`, `books`, `lendings`）の範囲では、次のとおりです。

| 関係 | 多重度 | 説明 |
|------|--------|------|
| **users** ↔ **lendings** | **1対多（1:N）** | 1人の利用者に複数の貸出レコード。各貸出は必ず1人の利用者に属する。 |
| **books** ↔ **lendings** | **1対多（1:N）** | 1冊の図書に複数の貸出履歴。各貸出は必ず1冊の図書について。 |
| **book_categories** ↔ **books** | **1対多（1:N）** | 1カテゴリに複数の図書。各図書は高々1カテゴリ（`category_id` は NULL 可＝カテゴリ未設定可）。 |

| 多重度 | 本DB内での有無 |
|--------|----------------|
| **1対1（1:1）** | 上記4テーブル間では**定義なし**。 |
| **多対多（N:M）** | 上記4テーブル間では**定義なし**。多対多は通常、**中間テーブル**で 1:N と N:1 に分解する。 |

### 設計書コメントの補足（テーブル定義外）

ER図のコメントに **users と user_roles の N:M** および **中間テーブル想定** が記載されていますが、本ドキュメントの**テーブル定義には `user_roles` は含まれていません**。Mermaid 図は、定義済みテーブルのみを対象としています。

---

## 参照

- `../../演習用/Day12_演習用_サンプルDB設計書.md`
- `Day12_演習1_サンプルDB設計書_分析.md`
