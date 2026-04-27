-- Day18 BtoBtoC ECモール PostgreSQL サンプルデータ投入
-- Prerequisite:
--   - Day18_BtoBtoC_DB_Create.sql 実行済み
--
-- Notes:
--   - 明示IDを使用し、ON CONFLICTで再実行可能にしている
--   - 本番データではなく、テスト用の最小〜中規模データ

BEGIN;

-- =========================================
-- 1. users / addresses / payment_methods / credit_card_contracts
-- =========================================
INSERT INTO users (id, email, password, name, phone_number, member_rank, rank_updated_at, created_at, updated_at, deleted_at)
VALUES
    (1, 'taro@example.com', '$2a$10$dummyhash_user1', '山田 太郎', '09011112222', 'GOLD', '2026-04-01 00:00:00', '2026-01-10 09:00:00', '2026-04-01 00:00:00', NULL),
    (2, 'hanako@example.com', '$2a$10$dummyhash_user2', '佐藤 花子', '09033334444', 'BRONZE', '2026-04-01 00:00:00', '2026-02-05 10:00:00', '2026-04-01 00:00:00', NULL),
    (3, 'jiro@example.com', '$2a$10$dummyhash_user3', '鈴木 次郎', '09055556666', 'REGULAR', NULL, '2026-03-20 13:00:00', NULL, NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO addresses (id, user_id, postal_code, prefecture, city, street, building_name, recipient_name, phone_number, is_default, created_at, updated_at)
VALUES
    (1, 1, '100-0001', '東京都', '千代田区', '千代田1-1-1', 'テストビル101', '山田 太郎', '09011112222', TRUE,  '2026-01-10 09:05:00', '2026-01-10 09:05:00'),
    (2, 1, '150-0001', '東京都', '渋谷区',   '神宮前2-2-2', NULL,         '山田 太郎', '09011112222', FALSE, '2026-01-15 12:00:00', NULL),
    (3, 2, '530-0001', '大阪府', '大阪市北区', '梅田3-3-3',   '梅田マンション303', '佐藤 花子', '09033334444', TRUE, '2026-02-05 10:05:00', NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO payment_methods (id, user_id, type, card_last_four, card_brand, expiry_month, expiry_year, is_default, external_payment_id, created_at, updated_at)
VALUES
    (1, 1, 'CREDIT_CARD', '4242', 'VISA',       12, 2029, TRUE,  'pm_user1_visa_4242', '2026-01-10 09:10:00', NULL),
    (2, 2, 'CREDIT_CARD', '1111', 'MASTERCARD',  8, 2028, TRUE,  'pm_user2_mc_1111',   '2026-02-05 10:10:00', NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO credit_card_contracts (id, user_id, contract_number, contract_date, is_active, created_at, updated_at)
VALUES
    (1, 1, 'CC-2026-000001', '2026-01-05', TRUE, '2026-01-05 00:00:00', '2026-04-01 00:00:00')
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 2. stores / store_users / store_banners
-- =========================================
INSERT INTO stores (id, name, company_name, company_code, postal_code, address, phone_number, email, representative_name, commercial_law_info, status, template_id, created_at, updated_at, deleted_at)
VALUES
    (1, 'ほしぞらマート',   '株式会社ほしぞら', 'HZ001', '160-0001', '東京都新宿区新宿1-1-1', '0312340001', 'contact@hoshizora.example.com', '星野 一郎', '特商法表記A', 'APPROVED', 1, '2026-01-01 09:00:00', '2026-04-20 10:00:00', NULL),
    (2, 'みどりショップ',   '合同会社みどり',   'MD001', '540-0001', '大阪府大阪市中央区1-2-3', '0612340002', 'support@midori.example.com',   '緑川 花',   '特商法表記B', 'APPROVED', 2, '2026-01-15 11:00:00', '2026-04-22 11:30:00', NULL),
    (3, '準備中ストア',     '株式会社準備中',   'PB001', '460-0001', '愛知県名古屋市中区1-1-1', '0521234000', 'info@pending.example.com',     '保留 次郎', '特商法表記C', 'PENDING',  NULL, '2026-04-25 09:00:00', NULL, NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO store_users (id, store_id, email, password, name, role, created_at, updated_at)
VALUES
    (1, 1, 'admin@hoshizora.example.com', '$2a$10$dummyhash_store1_admin',  '星野 店長',   'ADMIN',  '2026-01-01 09:10:00', NULL),
    (2, 1, 'seller@hoshizora.example.com','$2a$10$dummyhash_store1_seller', '販売 太郎',   'SELLER', '2026-01-02 10:00:00', NULL),
    (3, 2, 'admin@midori.example.com',    '$2a$10$dummyhash_store2_admin',  '緑川 店長',   'ADMIN',  '2026-01-15 11:10:00', NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO store_banners (id, store_id, image_url, link_url, display_order, is_active, created_at, updated_at)
VALUES
    (1, 1, 'https://cdn.example.com/store1/banner1.jpg', 'https://ecmall.example.com/store/1/campaign/spring', 1, TRUE, '2026-03-01 00:00:00', NULL),
    (2, 2, 'https://cdn.example.com/store2/banner1.jpg', 'https://ecmall.example.com/store/2/feature/new',      1, TRUE, '2026-03-05 00:00:00', NULL)
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 3. categories / products / product_images / product_variations
-- =========================================
INSERT INTO categories (id, name, description, parent_id, display_order, created_at, updated_at)
VALUES
    (1, '食品',   '食品カテゴリ',    NULL, 1, '2026-01-01 00:00:00', NULL),
    (2, '飲料',   '飲料カテゴリ',    1,    1, '2026-01-01 00:00:00', NULL),
    (3, 'お茶',   'お茶カテゴリ',    2,    1, '2026-01-01 00:00:00', NULL),
    (4, '日用品', '日用品カテゴリ',  NULL, 2, '2026-01-01 00:00:00', NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO products (id, store_id, category_id, name, description, price, main_image_url, total_stock, status, sales_start_at, sales_end_at, created_at, updated_at)
VALUES
    (1, 1, 3, 'ほしぞら緑茶 500ml', '国産茶葉を使ったペットボトル緑茶', 120.00, 'https://cdn.example.com/products/1/main.jpg', 200, 'PUBLISHED', '2026-01-10 00:00:00', NULL, '2026-01-10 00:00:00', '2026-04-20 09:00:00'),
    (2, 1, 4, 'キッチンスポンジ 5個セット', '耐久性の高いスポンジセット',      480.00, 'https://cdn.example.com/products/2/main.jpg',  80, 'PUBLISHED', '2026-02-01 00:00:00', NULL, '2026-02-01 00:00:00', '2026-04-18 10:00:00'),
    (3, 2, 3, 'みどり烏龍茶 2L',     'すっきりした味わいの烏龍茶',              210.00, 'https://cdn.example.com/products/3/main.jpg', 150, 'PUBLISHED', '2026-01-20 00:00:00', NULL, '2026-01-20 00:00:00', '2026-04-19 10:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO product_images (product_id, image_url)
VALUES
    (1, 'https://cdn.example.com/products/1/sub1.jpg'),
    (1, 'https://cdn.example.com/products/1/sub2.jpg'),
    (2, 'https://cdn.example.com/products/2/sub1.jpg'),
    (3, 'https://cdn.example.com/products/3/sub1.jpg')
ON CONFLICT (product_id, image_url) DO NOTHING;

INSERT INTO product_variations (id, product_id, sku_code, variation_name, color, size, price, stock, created_at, updated_at)
VALUES
    (1, 1, 'HZ-TEA-500-STD', '通常',          NULL, NULL, NULL,   120, '2026-01-10 00:00:00', NULL),
    (2, 2, 'HZ-SPG-5P-WHT',  'ホワイト 5個',  'WHITE', NULL, 480.00, 50, '2026-02-01 00:00:00', NULL),
    (3, 2, 'HZ-SPG-5P-BLK',  'ブラック 5個',  'BLACK', NULL, 500.00, 30, '2026-02-01 00:00:00', NULL),
    (4, 3, 'MD-OO-2L-STD',   '通常',          NULL, NULL, NULL,   150, '2026-01-20 00:00:00', NULL)
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 4. carts / cart_items
-- =========================================
INSERT INTO carts (id, user_id, created_at, updated_at)
VALUES
    (1, 1, '2026-04-25 08:00:00', '2026-04-26 12:00:00'),
    (2, 2, '2026-04-25 09:00:00', '2026-04-26 13:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO cart_items (id, cart_id, product_id, variation_id, quantity, created_at, updated_at)
VALUES
    (1, 1, 1, 1, 2, '2026-04-26 11:00:00', NULL),
    (2, 1, 2, 2, 1, '2026-04-26 11:05:00', NULL),
    (3, 2, 3, 4, 3, '2026-04-26 12:00:00', NULL)
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 5. orders / order_items
-- =========================================
INSERT INTO orders (
    order_number, user_id, store_id, address_id, payment_method_id,
    subtotal, shipping_fee, discount_amount, point_used, total_amount, status, created_at, updated_at
)
VALUES
    ('ORD-20260427-0001', 1, 1, 1, 1,  600.00, 550.00, 100.00,  50.00, 1000.00, 'DELIVERED', '2026-04-10 10:00:00', '2026-04-15 14:00:00'),
    ('ORD-20260427-0002', 2, 2, 3, 2,  630.00, 300.00,  80.00, 300.00,  550.00, 'PREPARING', '2026-04-26 15:30:00', '2026-04-26 18:00:00'),
    ('ORD-20260427-0003', 1, 1, 2, 1,  240.00, 550.00,   0.00,   0.00,  790.00, 'RETURNED',  '2026-03-05 09:00:00', '2026-03-20 16:00:00')
ON CONFLICT (order_number) DO NOTHING;

INSERT INTO order_items (id, order_id, product_id, variation_id, quantity, price, subtotal, created_at)
VALUES
    (1, 'ORD-20260427-0001', 1, 1, 5, 120.00, 600.00, '2026-04-10 10:00:00'),
    (2, 'ORD-20260427-0002', 3, 4, 3, 210.00, 630.00, '2026-04-26 15:30:00'),
    (3, 'ORD-20260427-0003', 1, 1, 2, 120.00, 240.00, '2026-03-05 09:00:00')
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 6. points / reviews / favorites
-- =========================================
INSERT INTO points (id, user_id, amount, type, order_id, expires_at, available_from, is_used, used_at, created_at)
VALUES
    (1, 1, 120.00, 'EARNED',   'ORD-20260427-0001', '2027-04-15 23:59:59', '2026-05-15 00:00:00', FALSE, NULL,                 '2026-04-15 14:00:00'),
    (2, 2, 300.00, 'USED',     'ORD-20260427-0002', NULL,                  '2026-04-26 15:30:00', TRUE,  '2026-04-26 15:30:00', '2026-04-26 15:30:00'),
    (3, 1,  50.00, 'REFUNDED', 'ORD-20260427-0003', '2027-03-20 23:59:59', '2026-03-20 16:00:00', FALSE, NULL,                 '2026-03-20 16:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO reviews (id, user_id, product_id, store_id, order_id, rating, comment, status, created_at, updated_at)
VALUES
    (1, 1, 1, 1, 'ORD-20260427-0001', 5, '香りがよく、毎日飲みやすいです。',          'PUBLISHED', '2026-04-16 10:00:00', NULL),
    (2, 2, NULL, 2, 'ORD-20260427-0002', 3, '発送前だが問い合わせ対応は普通。',       'PUBLISHED', '2026-04-26 20:00:00', NULL),
    (3, 1, 1, 1, 'ORD-20260427-0003', 2, '味はよいが梱包がつぶれていた。',            'HIDDEN',    '2026-03-10 12:00:00', '2026-03-12 08:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO favorite_products (id, user_id, product_id, created_at)
VALUES
    (1, 1, 1, '2026-04-01 09:00:00'),
    (2, 1, 3, '2026-04-02 09:00:00'),
    (3, 2, 2, '2026-04-02 10:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO favorite_stores (id, user_id, store_id, created_at)
VALUES
    (1, 1, 1, '2026-04-01 09:05:00'),
    (2, 2, 2, '2026-04-02 10:05:00')
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 7. coupons / coupon_usages
-- =========================================
INSERT INTO coupons (
    id, store_id, code, name, description, discount_type,
    discount_amount, discount_rate, minimum_purchase_amount, max_discount_amount,
    usage_limit, used_count, valid_from, valid_to, created_at, updated_at
)
VALUES
    (1, 1, 'HZ100OFF',  'ほしぞら100円OFF', '500円以上で100円引き', 'FIXED_AMOUNT', 100.00, NULL, 500.00, NULL, 1000, 1, '2026-04-01 00:00:00', '2026-05-31 23:59:59', '2026-04-01 00:00:00', NULL),
    (2, 2, 'MIDORI10',  'みどり10%OFF',     '1000円以上で10%引き',  'PERCENTAGE',   NULL,  10.0, 1000.00, 300.00, 500,  1, '2026-04-01 00:00:00', '2026-06-30 23:59:59', '2026-04-01 00:00:00', NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO coupon_usages (id, coupon_id, user_id, order_id, discount_amount, created_at)
VALUES
    (1, 1, 1, 'ORD-20260427-0001', 100.00, '2026-04-10 10:00:00'),
    (2, 2, 2, 'ORD-20260427-0002',  80.00, '2026-04-26 15:30:00')
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 8. return_requests / settlements / review_moderation_requests
-- =========================================
INSERT INTO return_requests (id, order_id, user_id, store_id, reason, status, store_message, return_address, created_at, updated_at)
VALUES
    (1, 'ORD-20260427-0003', 1, 1, '外箱の破損があり返品希望', 'COMPLETED', '返品受領後に返金処理済みです。', '東京都新宿区新宿1-1-1 ほしぞらマート返品窓口', '2026-03-08 10:00:00', '2026-03-20 16:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO settlements (
    id, store_id, settlement_month, total_sales, commission_rate, commission_amount,
    monthly_fee, settlement_amount, status, paid_at, created_at, updated_at
)
VALUES
    (1, 1, '2026-03',  9800.00, 5.00, 490.00, 50000.00, -40690.00, 'CONFIRMED', NULL,                 '2026-04-01 09:00:00', '2026-04-02 10:00:00'),
    (2, 2, '2026-03', 15200.00, 5.00, 760.00, 50000.00, -35560.00, 'PAID',      '2026-04-30 15:00:00', '2026-04-01 09:10:00', '2026-04-30 15:00:00')
ON CONFLICT (id) DO NOTHING;

INSERT INTO review_moderation_requests (
    id, review_id, store_id, request_type, reason, status, admin_comment, created_at, updated_at
)
VALUES
    (1, 3, 1, 'MODIFY', '事実誤認の記載があるため修正依頼', 'APPROVED', '不適切表現のみ修正して公開を継続', '2026-03-11 09:00:00', '2026-03-12 08:30:00')
ON CONFLICT (id) DO NOTHING;

-- =========================================
-- 9. Sequence adjust (when explicit IDs are used)
-- =========================================
SELECT setval('users_id_seq', COALESCE((SELECT MAX(id) FROM users), 1), true);
SELECT setval('addresses_id_seq', COALESCE((SELECT MAX(id) FROM addresses), 1), true);
SELECT setval('payment_methods_id_seq', COALESCE((SELECT MAX(id) FROM payment_methods), 1), true);
SELECT setval('credit_card_contracts_id_seq', COALESCE((SELECT MAX(id) FROM credit_card_contracts), 1), true);
SELECT setval('stores_id_seq', COALESCE((SELECT MAX(id) FROM stores), 1), true);
SELECT setval('store_users_id_seq', COALESCE((SELECT MAX(id) FROM store_users), 1), true);
SELECT setval('store_banners_id_seq', COALESCE((SELECT MAX(id) FROM store_banners), 1), true);
SELECT setval('categories_id_seq', COALESCE((SELECT MAX(id) FROM categories), 1), true);
SELECT setval('products_id_seq', COALESCE((SELECT MAX(id) FROM products), 1), true);
SELECT setval('product_variations_id_seq', COALESCE((SELECT MAX(id) FROM product_variations), 1), true);
SELECT setval('carts_id_seq', COALESCE((SELECT MAX(id) FROM carts), 1), true);
SELECT setval('cart_items_id_seq', COALESCE((SELECT MAX(id) FROM cart_items), 1), true);
SELECT setval('order_items_id_seq', COALESCE((SELECT MAX(id) FROM order_items), 1), true);
SELECT setval('points_id_seq', COALESCE((SELECT MAX(id) FROM points), 1), true);
SELECT setval('reviews_id_seq', COALESCE((SELECT MAX(id) FROM reviews), 1), true);
SELECT setval('favorite_products_id_seq', COALESCE((SELECT MAX(id) FROM favorite_products), 1), true);
SELECT setval('favorite_stores_id_seq', COALESCE((SELECT MAX(id) FROM favorite_stores), 1), true);
SELECT setval('coupons_id_seq', COALESCE((SELECT MAX(id) FROM coupons), 1), true);
SELECT setval('coupon_usages_id_seq', COALESCE((SELECT MAX(id) FROM coupon_usages), 1), true);
SELECT setval('return_requests_id_seq', COALESCE((SELECT MAX(id) FROM return_requests), 1), true);
SELECT setval('settlements_id_seq', COALESCE((SELECT MAX(id) FROM settlements), 1), true);
SELECT setval('review_moderation_requests_id_seq', COALESCE((SELECT MAX(id) FROM review_moderation_requests), 1), true);

COMMIT;
