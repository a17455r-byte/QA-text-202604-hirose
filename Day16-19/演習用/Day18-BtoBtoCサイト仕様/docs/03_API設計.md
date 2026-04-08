# API設計

## 1. API設計方針

### 1.1 RESTful API原則
- HTTPメソッドを適切に使用（GET, POST, PUT, DELETE）
- リソース指向のURL設計
- ステータスコードの適切な使用

### 1.2 認証・認可
- セッション認証を使用
- ロールベースアクセス制御（RBAC）

### 1.3 レスポンス形式
- JSON形式で返却
- エラーレスポンスは統一フォーマット

## 2. 個人ユーザー向けAPI

### 2.1 認証関連

#### POST /api/user/register
新規会員登録

**リクエストボディ**:
```json
{
  "email": "user@example.com",
  "password": "password123",
  "name": "山田太郎",
  "phoneNumber": "09012345678"
}
```

**レスポンス**: `201 Created`
```json
{
  "userId": 1,
  "email": "user@example.com",
  "name": "山田太郎"
}
```

#### POST /api/user/login
ログイン

**リクエストボディ**:
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**レスポンス**: `200 OK`
```json
{
  "userId": 1,
  "email": "user@example.com",
  "name": "山田太郎",
  "memberRank": "REGULAR"
}
```

#### POST /api/user/logout
ログアウト

**レスポンス**: `200 OK`

#### POST /api/user/password/reset
パスワードリセット申請

**リクエストボディ**:
```json
{
  "email": "user@example.com"
}
```

**レスポンス**: `200 OK`

#### POST /api/user/password/reset/confirm
パスワードリセット実行

**リクエストボディ**:
```json
{
  "token": "reset-token",
  "newPassword": "newpassword123"
}
```

**レスポンス**: `200 OK`

### 2.2 マイページ関連

#### GET /api/user/profile
プロフィール取得

**レスポンス**: `200 OK`
```json
{
  "userId": 1,
  "email": "user@example.com",
  "name": "山田太郎",
  "phoneNumber": "09012345678",
  "memberRank": "REGULAR",
  "rankUpdatedAt": "2024-01-01T00:00:00"
}
```

#### PUT /api/user/profile
プロフィール更新

**リクエストボディ**:
```json
{
  "name": "山田花子",
  "phoneNumber": "09012345678"
}
```

**レスポンス**: `200 OK`

#### DELETE /api/user/account
退会

**レスポンス**: `200 OK`

### 2.3 配送先住所関連

#### GET /api/user/addresses
配送先住所一覧取得

**レスポンス**: `200 OK`
```json
{
  "addresses": [
    {
      "id": 1,
      "postalCode": "1000001",
      "prefecture": "東京都",
      "city": "千代田区",
      "street": "千代田1-1-1",
      "buildingName": "サンプルビル101",
      "recipientName": "山田太郎",
      "phoneNumber": "09012345678",
      "isDefault": true
    }
  ]
}
```

#### POST /api/user/addresses
配送先住所登録

**リクエストボディ**:
```json
{
  "postalCode": "1000001",
  "prefecture": "東京都",
  "city": "千代田区",
  "street": "千代田1-1-1",
  "buildingName": "サンプルビル101",
  "recipientName": "山田太郎",
  "phoneNumber": "09012345678",
  "isDefault": false
}
```

**レスポンス**: `201 Created`

#### PUT /api/user/addresses/{addressId}
配送先住所更新

**レスポンス**: `200 OK`

#### DELETE /api/user/addresses/{addressId}
配送先住所削除

**レスポンス**: `200 OK`

### 2.4 決済情報関連

#### GET /api/user/payment-methods
決済情報一覧取得

**レスポンス**: `200 OK`
```json
{
  "paymentMethods": [
    {
      "id": 1,
      "type": "CREDIT_CARD",
      "cardLastFour": "1234",
      "cardBrand": "Visa",
      "expiryMonth": 12,
      "expiryYear": 2025,
      "isDefault": true
    }
  ]
}
```

#### POST /api/user/payment-methods
決済情報登録

**リクエストボディ**:
```json
{
  "type": "CREDIT_CARD",
  "cardNumber": "4111111111111111",
  "expiryMonth": 12,
  "expiryYear": 2025,
  "cvv": "123"
}
```

**レスポンス**: `201 Created`

#### DELETE /api/user/payment-methods/{paymentMethodId}
決済情報削除

**レスポンス**: `200 OK`

### 2.5 商品検索・閲覧関連

#### GET /api/products
商品一覧取得（検索）

**クエリパラメータ**:
- `keyword`: キーワード
- `categoryId`: カテゴリID
- `minPrice`: 最低価格
- `maxPrice`: 最高価格
- `minRating`: 最低評価
- `freeShipping`: 送料無料フラグ
- `page`: ページ番号（デフォルト: 1）
- `size`: ページサイズ（デフォルト: 20）

**レスポンス**: `200 OK`
```json
{
  "products": [
    {
      "id": 1,
      "name": "サンプル商品",
      "price": 1000,
      "mainImageUrl": "https://example.com/image.jpg",
      "storeName": "サンプル店舗",
      "averageRating": 4.5,
      "reviewCount": 10
    }
  ],
  "totalElements": 100,
  "totalPages": 5,
  "currentPage": 1
}
```

#### GET /api/products/{productId}
商品詳細取得

**レスポンス**: `200 OK`
```json
{
  "id": 1,
  "name": "サンプル商品",
  "description": "商品説明",
  "price": 1000,
  "mainImageUrl": "https://example.com/image.jpg",
  "imageUrls": ["https://example.com/image1.jpg"],
  "store": {
    "id": 1,
    "name": "サンプル店舗"
  },
  "category": {
    "id": 1,
    "name": "カテゴリ名"
  },
  "variations": [
    {
      "id": 1,
      "variationName": "赤/Lサイズ",
      "price": 1000,
      "stock": 10
    }
  ],
  "reviews": [
    {
      "id": 1,
      "rating": 5,
      "comment": "良い商品です",
      "userName": "山田太郎",
      "createdAt": "2024-01-01T00:00:00"
    }
  ]
}
```

### 2.6 カート関連

#### GET /api/cart
カート内容取得

**レスポンス**: `200 OK`
```json
{
  "cartItems": [
    {
      "id": 1,
      "product": {
        "id": 1,
        "name": "サンプル商品",
        "price": 1000,
        "mainImageUrl": "https://example.com/image.jpg"
      },
      "variation": {
        "id": 1,
        "variationName": "赤/Lサイズ"
      },
      "quantity": 2,
      "subtotal": 2000,
      "storeId": 1,
      "storeName": "サンプル店舗"
    }
  ],
  "stores": [
    {
      "storeId": 1,
      "storeName": "サンプル店舗",
      "items": [...],
      "subtotal": 2000
    }
  ]
}
```

#### POST /api/cart/items
カートに商品追加

**リクエストボディ**:
```json
{
  "productId": 1,
  "variationId": 1,
  "quantity": 2
}
```

**レスポンス**: `201 Created`

#### PUT /api/cart/items/{cartItemId}
カートアイテム数量変更

**リクエストボディ**:
```json
{
  "quantity": 3
}
```

**レスポンス**: `200 OK`

#### DELETE /api/cart/items/{cartItemId}
カートアイテム削除

**レスポンス**: `200 OK`

### 2.7 購入関連

#### POST /api/orders
注文確定

**リクエストボディ**:
```json
{
  "storeId": 1,
  "addressId": 1,
  "paymentMethodId": 1,
  "cartItemIds": [1, 2],
  "couponCode": "COUPON123",
  "pointUsed": 100
}
```

**レスポンス**: `201 Created`
```json
{
  "orderNumber": "ORD1234567890",
  "totalAmount": 1900,
  "status": "PENDING"
}
```

#### GET /api/orders
注文履歴一覧取得

**クエリパラメータ**:
- `page`: ページ番号
- `size`: ページサイズ

**レスポンス**: `200 OK`
```json
{
  "orders": [
    {
      "orderNumber": "ORD1234567890",
      "storeName": "サンプル店舗",
      "totalAmount": 1900,
      "status": "SHIPPED",
      "createdAt": "2024-01-01T00:00:00"
    }
  ],
  "totalElements": 10,
  "totalPages": 1,
  "currentPage": 1
}
```

#### GET /api/orders/{orderNumber}
注文詳細取得

**レスポンス**: `200 OK`
```json
{
  "orderNumber": "ORD1234567890",
  "store": {
    "id": 1,
    "name": "サンプル店舗"
  },
  "shippingAddress": {...},
  "orderItems": [...],
  "subtotal": 2000,
  "shippingFee": 500,
  "discountAmount": 100,
  "pointUsed": 100,
  "totalAmount": 1900,
  "status": "SHIPPED",
  "createdAt": "2024-01-01T00:00:00"
}
```

#### POST /api/orders/{orderNumber}/cancel
注文キャンセル

**レスポンス**: `200 OK`

### 2.8 お気に入り関連

#### GET /api/user/favorites/products
お気に入り商品一覧取得

**レスポンス**: `200 OK`

#### POST /api/user/favorites/products/{productId}
お気に入り商品登録

**レスポンス**: `201 Created`

#### DELETE /api/user/favorites/products/{productId}
お気に入り商品削除

**レスポンス**: `200 OK`

#### GET /api/user/favorites/stores
お気に入り店舗一覧取得

**レスポンス**: `200 OK`

#### POST /api/user/favorites/stores/{storeId}
お気に入り店舗登録

**レスポンス**: `201 Created`

#### DELETE /api/user/favorites/stores/{storeId}
お気に入り店舗削除

**レスポンス**: `200 OK`

### 2.9 レビュー関連

#### POST /api/reviews
レビュー投稿

**リクエストボディ**:
```json
{
  "orderId": "ORD1234567890",
  "productId": 1,
  "storeId": 1,
  "rating": 5,
  "comment": "良い商品です"
}
```

**レスポンス**: `201 Created`

#### GET /api/reviews
レビュー一覧取得（自分のレビュー）

**レスポンス**: `200 OK`

### 2.10 ポイント関連

#### GET /api/user/points
ポイント一覧取得

**レスポンス**: `200 OK`
```json
{
  "totalPoints": 1000,
  "availablePoints": 800,
  "points": [
    {
      "id": 1,
      "amount": 100,
      "type": "EARNED",
      "availableFrom": "2024-02-01T00:00:00",
      "expiresAt": "2025-01-01T00:00:00",
      "isUsed": false
    }
  ]
}
```

### 2.11 返品関連

#### POST /api/orders/{orderNumber}/return
返品申請

**リクエストボディ**:
```json
{
  "reason": "商品に不備があったため"
}
```

**レスポンス**: `201 Created`

#### GET /api/orders/{orderNumber}/return
返品申請状況取得

**レスポンス**: `200 OK`

## 3. 出店法人向けAPI

### 3.1 認証関連

#### POST /api/store/register
出店申請

**リクエストボディ**:
```json
{
  "storeName": "サンプル店舗",
  "companyName": "サンプル株式会社",
  "email": "store@example.com",
  "password": "password123",
  "representativeName": "代表者名",
  "companyCode": "1234567890123"
}
```

**レスポンス**: `201 Created`

#### POST /api/store/login
ログイン

**レスポンス**: `200 OK`

### 3.2 店舗管理関連

#### GET /api/store/profile
店舗情報取得

**レスポンス**: `200 OK`

#### PUT /api/store/profile
店舗情報更新

**レスポンス**: `200 OK`

#### GET /api/store/dashboard
ダッシュボード情報取得

**レスポンス**: `200 OK`
```json
{
  "newOrders": 5,
  "totalSales": 100000,
  "totalProducts": 50
}
```

### 3.3 商品管理関連

#### GET /api/store/products
商品一覧取得

**クエリパラメータ**:
- `status`: ステータス
- `page`: ページ番号
- `size`: ページサイズ

**レスポンス**: `200 OK`

#### POST /api/store/products
商品登録

**リクエストボディ**:
```json
{
  "name": "サンプル商品",
  "description": "商品説明",
  "price": 1000,
  "categoryId": 1,
  "totalStock": 100,
  "salesStartAt": "2024-01-01T00:00:00",
  "variations": [
    {
      "variationName": "赤/Lサイズ",
      "price": 1000,
      "stock": 50
    }
  ]
}
```

**レスポンス**: `201 Created`

#### PUT /api/store/products/{productId}
商品更新

**レスポンス**: `200 OK`

#### DELETE /api/store/products/{productId}
商品削除

**レスポンス**: `200 OK`

### 3.4 注文管理関連

#### GET /api/store/orders
注文一覧取得

**クエリパラメータ**:
- `status`: ステータス
- `page`: ページ番号
- `size`: ページサイズ

**レスポンス**: `200 OK`

#### GET /api/store/orders/{orderNumber}
注文詳細取得

**レスポンス**: `200 OK`

#### PUT /api/store/orders/{orderNumber}/status
注文ステータス更新

**リクエストボディ**:
```json
{
  "status": "SHIPPED"
}
```

**レスポンス**: `200 OK`

#### POST /api/store/orders/{orderNumber}/cancel
注文キャンセル（店舗側）

**レスポンス**: `200 OK`

### 3.5 レビュー管理関連

#### GET /api/store/reviews
レビュー一覧取得

**レスポンス**: `200 OK`

#### POST /api/store/reviews/{reviewId}/moderation-request
レビュー修正・削除依頼

**リクエストボディ**:
```json
{
  "requestType": "DELETE",
  "reason": "不適切な内容のため"
}
```

**レスポンス**: `201 Created`

### 3.6 返品対応関連

#### GET /api/store/return-requests
返品申請一覧取得

**レスポンス**: `200 OK`

#### PUT /api/store/return-requests/{returnRequestId}/approve
返品承認

**リクエストボディ**:
```json
{
  "returnAddress": "返送先住所"
}
```

**レスポンス**: `200 OK`

#### PUT /api/store/return-requests/{returnRequestId}/reject
返品却下

**リクエストボディ**:
```json
{
  "reason": "返品不可理由"
}
```

**レスポンス**: `200 OK`

### 3.7 クーポン管理関連

#### GET /api/store/coupons
クーポン一覧取得

**レスポンス**: `200 OK`

#### POST /api/store/coupons
クーポン発行

**リクエストボディ**:
```json
{
  "code": "COUPON123",
  "name": "サンプルクーポン",
  "discountType": "PERCENTAGE",
  "discountRate": 10,
  "minimumPurchaseAmount": 1000,
  "validFrom": "2024-01-01T00:00:00",
  "validTo": "2024-12-31T23:59:59"
}
```

**レスポンス**: `201 Created`

## 4. システム管理者向けAPI

### 4.1 出店管理関連

#### GET /api/admin/stores
店舗一覧取得

**レスポンス**: `200 OK`

#### GET /api/admin/stores/{storeId}
店舗詳細取得

**レスポンス**: `200 OK`

#### PUT /api/admin/stores/{storeId}/approve
出店承認

**レスポンス**: `200 OK`

#### PUT /api/admin/stores/{storeId}/reject
出店却下

**レスポンス**: `200 OK`

#### PUT /api/admin/stores/{storeId}/suspend
店舗停止

**レスポンス**: `200 OK`

#### PUT /api/admin/stores/{storeId}/delete-request/approve
退店申請承認

**レスポンス**: `200 OK`

### 4.2 ユーザー管理関連

#### GET /api/admin/users
ユーザー一覧取得

**レスポンス**: `200 OK`

#### GET /api/admin/users/{userId}
ユーザー詳細取得

**レスポンス**: `200 OK`

### 4.3 精算管理関連

#### GET /api/admin/settlements
精算一覧取得

**レスポンス**: `200 OK`

#### POST /api/admin/settlements/{settlementId}/confirm
精算確定

**レスポンス**: `200 OK`

#### POST /api/admin/settlements/{settlementId}/pay
精算実行

**レスポンス**: `200 OK`

### 4.4 返金処理関連

#### GET /api/admin/refunds
返金一覧取得

**レスポンス**: `200 OK`

#### POST /api/admin/refunds/{refundId}/process
返金処理実行

**レスポンス**: `200 OK`

### 4.5 カテゴリ管理関連

#### GET /api/admin/categories
カテゴリ一覧取得

**レスポンス**: `200 OK`

#### POST /api/admin/categories
カテゴリ登録

**レスポンス**: `201 Created`

#### PUT /api/admin/categories/{categoryId}
カテゴリ更新

**レスポンス**: `200 OK`

#### DELETE /api/admin/categories/{categoryId}
カテゴリ削除

**レスポンス**: `200 OK`

### 4.6 レビュー管理関連

#### GET /api/admin/review-moderation-requests
レビュー修正・削除依頼一覧取得

**レスポンス**: `200 OK`

#### PUT /api/admin/review-moderation-requests/{requestId}/approve
レビュー修正・削除承認

**レスポンス**: `200 OK`

#### PUT /api/admin/review-moderation-requests/{requestId}/reject
レビュー修正・削除却下

**レスポンス**: `200 OK`

### 4.7 クレジットカード契約情報関連

#### POST /api/admin/credit-card-contracts/upload
CSVアップロード

**リクエスト**: multipart/form-data
- `file`: CSVファイル

**レスポンス**: `200 OK`

## 5. エラーレスポンス

### 5.1 エラーレスポンス形式
```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "エラーメッセージ",
    "details": {}
  }
}
```

### 5.2 主要なエラーコード
- `VALIDATION_ERROR`: バリデーションエラー
- `UNAUTHORIZED`: 認証エラー
- `FORBIDDEN`: 権限エラー
- `NOT_FOUND`: リソース不存在
- `CONFLICT`: 競合エラー（例: 在庫不足）
- `INTERNAL_SERVER_ERROR`: サーバーエラー

## 6. 認証・認可

### 6.1 セッション認証
- ログイン成功時にセッションを確立
- セッションIDをCookieで管理
- 各リクエストでセッションを検証

### 6.2 ロールベースアクセス制御
- `ROLE_USER`: 個人ユーザー
- `ROLE_STORE_ADMIN`: 店舗管理者
- `ROLE_STORE_SELLER`: 店舗一般販売者
- `ROLE_ADMIN`: システム管理者

