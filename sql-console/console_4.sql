-- BEGIN;
-- SELECT id, name, stock FROM products WHERE id = 1 FOR UPDATE;
-- UPDATE products SET stock = stock - 1 WHERE id = 1;
-- COMMIT;

-- BEGIN;
-- SELECT id, user_id, status
-- FROM orders
-- WHERE status = 'pending'
-- ORDER BY id ASC
-- FOR UPDATE SKIP LOCKED LIMIT 1;

-- BEGIN;
-- SELECT id, stock FROM products
-- WHERE id = 1 FOR UPDATE;
--
-- SELECT id, stock FROM products
-- WHERE id = 2 FOR UPDATE;

-- SELECT * FROM generate_series(1, 5) as n;
--
-- SELECT * FROM generate_series(1, 10, 2) as n;
--
-- SELECT gs::DATE as report_date
-- FROM generate_series(
--      '2026-12-01'::timestamptz,
--      '2026-12-07'::timestamptz,
--      INTERVAL '1 day'
--      ) as gs

INSERT INTO orders_large (order_code, user_id, status, total_amount, created_at)
SELECT
    'ORD-' || lpad(gs::TEXT, 8, '0') as order_code,
    floor(random() * 100000 + 1)::BIGINT as user_ud,
    (ARRAY['pending', 'paid', 'shipped', 'completed', 'cancelled'])[floor(random() * 5 + 1)] as status,
    ROUND((random() * 50000000 + 50000)::numeric, 2) as total_amount,
    now() - (random() * INTERVAL '730 days') AS created_at
FROM generate_series(1, 2000000) as gs;

ANALYZE orders_large;

SELECT COUNT(*) AS total_rows,
       pg_size_pretty(pg_relation_size('orders_large')) as table_size,
       pg_size_pretty(pg_indexes_size('orders_large')) as index_size,
       pg_size_pretty(pg_total_relation_size('orders_large')) as total_size
FROM orders_large;

-- CREATE INDEX idx_orders_large_code ON orders_large(order_code varchar_pattern_ops);
--
-- DROP INDEX idx_orders_large_code;

-- EXPLAIN analyse SELECT * FROM orders_large WHERE order_code LIKE '%ORD-000014%';
--
-- SELECT indexrelname as index_name,
--        idx_scan as times_used,
--        pg_size_pretty(pg_relation_size(indexrelid)) as index_size
-- FROM pg_stat_user_indexes
-- WHERE relname = 'orders_large'
-- ORDER BY idx_scan ASC

-- CREATE INDEX idx_orders_large_pending
-- ON orders_large(created_at DESC)
-- WHERE status = 'pending';
--
-- CREATE UNIQUE INDEX idx_users_active_email
-- ON users(email)
-- WHERE deleted_at IS NULL;
--
-- EXPLAIN analyse SELECT * FROM orders_large
-- WHERE status = 'completed'
-- ORDER BY created_at DESC
-- LIMIT 100

-- CREATE INDEX idx_orders_large_code
-- ON orders_large(LOWER(order_code));
--
-- EXPLAIN analyse SELECT * FROM orders_large WHERE total_amount * 1.1 > 485932870
-- LIMIT 200;

-- ALTER TABLE order_items
-- ADD COLUMN line_total NUMERIC(14, 2)
-- GENERATED ALWAYS AS (quantity * unit_price) STORED;

-- SELECT * FROM orders_large
--                          WHERE id < 5000000
--                          ORDER BY id desc LIMIT 20

-- EXPLAIN analyse SELECT * FROM orders_large LIMIT 20 OFFSET 1500000;
-- VACUUM ANALYZE orders_large;
-- EXPLAIN analyse SELECT o.*
-- FROM orders_large as o
-- INNER JOIN  (
--     SELECT id
--     FROM orders_large
--     ORDER BY created_at desc, id desc
--     LIMIT 20 OFFSET 1500000
-- ) AS sub ON o.id = sub.id
-- ORDER BY o.created_at DESC, o.id DESC;

-- CREATE TABLE products_search(
--     id bigint generated always as identity primary key,
--     name text not null,
--     attributes jsonb not null,
--     description text not null
-- );
--
-- insert into products_search(name, attributes, description)
-- SELECT
--     'Product #' || gs,
--     jsonb_build_object(
--         'brand', (ARRAY['Apple', 'Samsung', 'Sony', 'Dell', 'Asus', 'Lenovo'])[floor(random() * 6 + 1)],
--         'ram', (ARRAY[8, 16, 32, 64])[floor(random() * 4 + 1)],
--         'tags', CASE WHEN gs % 5000 = 0 THEN '["flagship", "limited", "pro"]'::jsonb
--         ELSE '["standard", "office"]'::jsonb END
--     ),
--     CASE
--         WHEN gs % 10000 = 0 THEN 'High performance laptop for backend postgresql database engineering'
--         ELSE 'Standard electronic device for daily office work and entertainment'
--     END
-- FROM generate_series(1, 500000) as gs;
--
-- ANALYZE products_search;
--
-- EXPLAIN ANALYZE select id, name, attributes
-- FROM products_search
-- WHERE attributes @> '{"brand": "Apple", "tags": ["limited"]}';
--
-- CREATE INDEX idx_products_search_attr_gin
-- ON products_search USING GIN(attributes jsonb_path_ops);

-- CREATE INDEX idx_products_search_desc_fts
-- ON products_search using GIN(to_tsvector('english', description));
--
-- SELECT id, name, description
-- FROM products_search
-- WHERE to_tsvector('english', description) @@ to_tsquery('english', 'unicode');
--
-- EXPLAIN ANALYZE SELECT id, name, description FROM products_search WHERE description ilike '%uni%';
--
-- CREATE EXTENSION pg_trgm;
--
-- CREATE INDEX idx_products_search_desc_trgm
-- ON products_search USING GIN(description gin_trgm_ops);
--
-- EXPLAIN ANALYZE SELECT id, name, description
-- FROM products_search
-- WHERE word_similarity('uni', description) > 0.5








