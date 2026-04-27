# 総合ECモール 画面遷移図

**出典:** `Day16-19/演習用/Day18-BtoBtoCサイト仕様/docs/04_画面設計.md`  
**補足:** 同ドキュメント「6. 画面遷移図」のテキストフローを、Mermaid で可視化し、認証・マイページ・店舗・管理を追記したものです。

---

## 1. 個人ユーザー：認証まわり

```mermaid
flowchart TD
    subgraph unauth[未ログイン]
        T["/ モールTOP"]
    end
    L["/login ログイン"]
    R["/register 新規登録"]
    PR1["/password/reset リセット申請"]
    PR2["/password/reset/confirm リセット実行"]

    T --> L
    T --> R
    L -->|パスワード忘れ| PR1
    L -->|新規登録| R
    PR1 --> PR2
    L -->|成功| T
    R -->|登録完了| T
    PR2 -->|完了| L
```

---

## 2. 個人ユーザー：商品購入メインフロー（画面設計 6.1 準拠）

```mermaid
flowchart TD
    TOP["/ モールTOP"]
    PL["/products 商品検索結果"]
    PD["/products/{productId} 商品詳細"]
    CART["/cart カート"]
    CHK["/orders/checkout?storeId= 購入手続き"]
    CMP["/orders/complete 購入完了"]

    TOP -->|検索・カテゴリ| PL
    PL --> PD
    TOP --> PD
    PD -->|カートに追加| CART
    CART -->|店舗ごと購入手続き| CHK
    CHK -->|注文確定| CMP
    CMP -->|注文履歴| UO["/user/orders 購入履歴"]
    CMP -->|トップ| TOP
```

> カートでは**異なる店舗の商品混在時に注意表示**があり、**店舗ごと**に購入手続きへ進む想定（要件・画面設計の記述に基づく）。

---

## 3. 個人ユーザー：マイページ・注文・返品（ハブ中心）

```mermaid
flowchart TD
    MP["/user/mypage マイページTOP"]
    UO["/user/orders 購入履歴"]
    UOD["/user/orders/{orderNumber} 注文詳細"]
    RET["/user/orders/{orderNumber}/return 返品申請"]
    RTS["/user/orders/{orderNumber}/return/status 返品状況"]
    PRF["/user/profile 登録情報"]
    PRFE["/user/profile/edit 登録情報編集"]
    ADR["/user/addresses 配送先一覧"]
    ADRN["/user/addresses/new 等 登録・編集"]
    PAY["/user/payment-methods 決済一覧"]
    PAYN["/user/payment-methods/new 決済登録"]
    FAVP["/user/favorites/products お気に入り商品"]
    FAVS["/user/favorites/stores お気に入り店舗"]
    PTS["/user/points ポイント履歴"]
    REV["/user/reviews レビュー一覧"]
    ST["/stores/{storeId} 店舗TOP"]

    MP --> UO
    MP --> PRF
    MP --> ADR
    MP --> PAY
    MP --> FAVP
    MP --> FAVS
    MP --> PTS
    MP --> REV
    UO --> UOD
    UOD -->|返品| RET
    UOD -->|状況確認| RTS
    RET --> RTS
    PRF --> PRFE
    ADR --> ADRN
    PAY --> PAYN
    FAVP --> PD2["/products/{id} 等"]
    FAVS --> ST
```

---

## 4. 店舗TOP・お気に入り（画面設計 6.2 準拠）

```mermaid
flowchart LR
    PD["商品詳細 /products/{id}"]
    MP["マイお気に入り店舗 /user/favorites/stores"]
    TOP["モールTOP /"]
    ST["店舗TOP /stores/{storeId}"]

    PD -->|店舗名リンク| ST
    MP --> ST
    TOP -->|おすすめ店舗| ST
```

---

## 5. 出店法人向け（要ログイン想定の主導線）

```mermaid
flowchart TD
    SL["/store/login 店舗ログイン"]
    SR["/store/register 出店申請"]
    D["/store/dashboard ダッシュボード"]
    SP["/store/products 商品一覧"]
    SPN["/store/products/new 等 登録・編集"]
    SO["/store/orders 注文一覧"]
    SOD["/store/orders/{orderNumber} 注文詳細"]
    SRV["/store/reviews レビュー一覧"]
    RR["/store/return-requests 返品一覧"]
    RRD["/store/return-requests/{id} 返品対応"]
    SET["/store/settings 店舗情報"]
    CPN["/store/coupons クーポン"]
    CPN2["/store/coupons/new 等 発行・編集"]

    SL --> D
    SR -->|申請後は運営審査想定| SL
    D --> SP
    D --> SO
    D --> SRV
    D --> RR
    D --> SET
    D --> CPN
    SP --> SPN
    SO --> SOD
    RR --> RRD
    CPN --> CPN2
```

---

## 6. システム管理者向け（代表導線）

```mermaid
flowchart TD
    subgraph admin[管理画面 例]
        PEND["/admin/stores/pending 出店申請一覧"]
        STL["/admin/stores 店舗一覧"]
        SETT["/admin/settlements 精算"]
        REF["/admin/refunds 返金"]
        CAT["/admin/categories カテゴリ"]
        MOD["/admin/review-moderation-requests レビュー依頼"]
        CSV["/admin/credit-card-contracts/upload CSV"]
    end
    PEND --> STL
```

> 管理画面の**入口URL・ナビ一括**は `04_画面設計.md` に集約されていないため、上記は**同ドキュメントに列挙された画面同士の参照関係**をざっくり示すレベルです。

---

## 7. 文書上の定義との対応

| 参照 | 本ファイルでの扱い |
|------|-------------------|
| 6.1 商品購入導線 | セクション2 |
| 6.2 店舗画面への遷移 | セクション4（＋セクション2・3 から `店舗TOP` へ入る線） |
| 各節の URL | ノード表記に反映 |
