-- 1. Bọc hàm lên cột thời gian trong báo cáo doanh thu

SELECT id, order_code, total_amount
FROM orders
WHERE TO_CHAR(created_at, 'YYYY-MM') = '2026-12'
  AND status = 'paid';

-- Giải pháp

CREATE INDEX CONCURRENTLY idx_orders_status_created 
ON orders (status, created_at);

SELECT id, order_code, total_amount
FROM orders
WHERE status = 'paid'
  AND created_at >= '2026-12-01 00:00:00+07'
  AND created_at <  '2027-01-01 00:00:00+07';

-- 2. Phân trang sâu bằng OFFSET làm sập CPU

SELECT id, order_code, total_amount, created_at
FROM orders
ORDER BY created_at DESC, id DESC
LIMIT 20 OFFSET 1000000;

-- Giải pháp

CREATE INDEX CONCURRENTLY idx_orders_created_id_desc 
ON orders (created_at DESC, id DESC);

SELECT id, order_code, total_amount, created_at
FROM orders
WHERE (created_at, id) < ('2026-12-09 15:00:00+07', 854321)
ORDER BY created_at DESC, id DESC
LIMIT 20;

-- 3. Tìm kiếm sản phẩm bằng ILIKE '%keyword%' không dấu

SELECT id, name, price
FROM products
WHERE name ILIKE '%dien thoai%' 
   OR specs ->> 'brand' ILIKE '%apple%';

-- Giải pháp

CREATE INDEX CONCURRENTLY idx_products_search_gin 
ON products USING GIN (search_vector);

SELECT id, name, price
FROM products
WHERE search_vector @@ websearch_to_tsquery('vn_simple', 'dien thoai iphone')
ORDER BY ts_rank(search_vector, websearch_to_tsquery('vn_simple', 'dien thoai iphone')) DESC
LIMIT 20;

-- 4. Worker quét đơn hàng pending trên bảng 5 triệu dòng

SELECT id, order_code
FROM orders
WHERE status = 'pending'
  AND created_at < NOW() - INTERVAL '15 minutes';

-- Giải pháp

CREATE INDEX CONCURRENTLY idx_orders_pending_created 
ON orders (created_at)
WHERE status = 'pending';

-- 5. Correlated Subquery trong báo cáo tổng hợp

SELECT 
    u.id,
    u.full_name,
    (SELECT COUNT(*) FROM orders o WHERE o.user_id = u.id) AS total_orders,
    (SELECT COALESCE(SUM(total_amount), 0) FROM orders o WHERE o.user_id = u.id) AS total_spent
FROM users u
LIMIT 1000;

-- Giải pháp

CREATE INDEX CONCURRENTLY idx_orders_user_id ON orders (user_id);

WITH user_stats AS (
    SELECT 
        user_id,
        COUNT(*) AS total_orders,
        SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY user_id
)
SELECT 
    u.id,
    u.full_name,
    COALESCE(s.total_orders, 0) AS total_orders,
    COALESCE(s.total_spent, 0) AS total_spent
FROM users u
LEFT JOIN user_stats s ON u.id = s.user_id
LIMIT 1000;
