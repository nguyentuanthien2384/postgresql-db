-- CREATE TABLE event_logs (
--     id bigint generated always as identity primary key,
--     event_type varchar(30) not null,
--     payload text not null,
--     created_at timestamptz not null
-- );
--
-- INSERT INTO event_logs(event_type, payload, created_at)
-- SELECT
--     (
--     ARRAY['LOGIN', 'ORDER_CREATED', 'PAYMENT_OK', 'LOGOUT'])[floor(random() * 4 + 1)],
--     'Event log payload detail #' || gs,
--     '2026-01-01 00:00:00+07'::TIMESTAMPTZ + (gs * INTERVAL '10 seconds')
--
--     FROM generate_series(1, 2000000) as gs;
-- analyse event_logs;
--
-- CREATE INDEX idx_event_logs_created_btree ON event_logs USING btree(created_at);
-- CREATE INDEX idx_event_logs_created_brin ON event_logs USING brin(created_at);
--
-- SELECT
--     pg_size_pretty(pg_relation_size('event_logs')) as table_size,
--     pg_size_pretty(pg_relation_size('idx_event_logs_created_btree')) as btree_size,
--     pg_size_pretty(pg_relation_size('idx_event_logs_created_brin')) as brin_size;
--
-- DROP INDEX idx_event_logs_created_brin;
--
-- EXPLAIN  ANALYZE
-- select * from event_logs
-- WHERE created_at >= '2025-12-31 17:00:10+00'
-- AND created_at <= '2025-12-31 18:10:10+00';

CREATE TABLE products_jsonb (
    id bigint generated always as identity primary key,
    name varchar(150) not null,
    category varchar(50) not null,
    specs jsonb not null default '{}'::jsonb
);

INSERT INTO products_jsonb (name, category, specs) VALUES
(
    'MacBook Pro M4',
    'laptop',
    '{
        "brand": "Apple",
        "ram_gb": 32,
        "cpu": {"chip": "M4 Pro", "cores": 14},
        "ports": ["HDMI", "Thunderbolt 5", "MagSafe"],
        "variants": [
            {"color": "Space Black", "stock": 10},
            {"color": "Silver", "stock": 5}
        ]
    }'::jsonb
),
(
    'Áo Thun Cotton Basic',
    'fashion',
    '{
        "brand": "Coolmate",
        "material": "100% Cotton",
        "sizes": ["M", "L", "XL"],
        "variants": [
            {"color": "Black", "stock": 50},
            {"color": "White", "stock": 0}
        ]
    }'::jsonb
);

SELECT
    name,
    specs -> 'brand' as brand_jsonb,
    specs ->> 'brand' as brand_text
FROM products_jsonb;

SELECT
    name,
    specs -> 'cpu' ->> 'chip' as cpu_chip,
    specs #>> '{cpu, cores}' as cpu_cores,
    specs -> 'ports' ->> 0 as first_port
FROM products_jsonb
WHERE category = 'laptop';

SELECT name, (specs ->> 'ram_gb')::INT as ram
FROM products_jsonb
WHERE (specs ->> 'ram_gb')::INT >= 16;

UPDATE products_jsonb
SET specs = specs || '{"warranty_months": 12, "origin": "Vietnam"}'::jsonb
WHERE name = 'MacBook Pro M4';

UPDATE products_jsonb
SET specs = jsonb_set(specs, '{cpu, cores}', '16'::jsonb, true)
WHERE name = 'MacBook Pro M4';

UPDATE products_jsonb
SET specs = specs - 'origin'
WHERE name = 'MacBook Pro M4';

UPDATE products_jsonb SET specs = specs #- '{cpu, cores}'
WHERE name = 'MacBook Pro M4';

SELECT
    p.name,
    v ->> 'color' as color,
    (v ->> 'stock') as stock
FROM products_jsonb as p
CROSS JOIN LATERAL jsonb_array_elements(p.specs -> 'variants') as v
WHERE (v ->> 'stock')::INT > 0;

CREATE TABLE posts_demo (
    id bigint generated always as identity primary key,
    title varchar(200) not null,
    tags TEXT[] NOT NULL default '{}'
);

INSERT INTO posts_demo(title, tags) VALUES
('Tối ưu Postgresql cho backend', ARRAY['postgresql', 'database', 'backend']),
('Xây dựng api nodejs', ARRAY['nodejs', 'backend', 'api']),
('Docker toàn tập', '{docker, devops, backend}');

SELECT title, tags[1] as first_tag, array_length(tags, 1) as total_tags
FROM posts_demo;

SELECT title, tags FROM posts_demo
WHERE 'postgresql' = ANY(tags);

SELECT title, tags FROM posts_demo
WHERE tags @> ARRAY['backend', 'api'];

SELECT title, tags FROM posts_demo
WHERE tags && array['docker', 'nodejs'];

UPDATE posts_demo
SET tags =array_append(tags, 'hieu nang')
WHERE id = 1;

UPDATE posts_demo
SET tags = array_remove(tags, 'api')
WHERE id = 2;

SELECT tag, COUNT(*) AS post_count
FROM posts_demo cross join
lateral unnest(tags) as tag
GROUP BY tag
ORDER BY post_count DESC;

SELECT unnest(ARRAY['A', 'B', 'C']);

SELECT array_agg(title ORDER BY id DESC ) as all_titles
FROM posts_demo;

CREATE TYPE ticket_status AS enum('open', 'in_process', 'resolved', 'closed');

CREATE TABLE tickets_demo (
    id bigint generated always as identity primary key,
    subject varchar(200) not null,
    status ticket_status not null default 'open'
);

INSERT INTO tickets_demo(subject, status)
VALUES ('Lỗi không thanh toán được', 'open1'),
    ('Yêu cầu xuất hóa đơn', 'in_process2');

CREATE EXTENSION IF not exists unaccent;

SELECT unaccent('Điện thoại iPhone 16 pro max - Bàn phím cơ');

CREATE OR REPLACE FUNCTION f_unaccent(text)
RETURNS text as $$
    SELECT public.unaccent('public.unaccent', $1);
    $$ LANGUAGE sql IMMUTABLE PARALLEL SAFE STRICT;

CREATE TABLE products_vn (
    id bigint generated always as identity primary key,
    name varchar(200) not null,
    description text not null,
    search_vector tsvector generated always as (
        setweight(to_tsvector('simple', f_unaccent(coalesce(name, ''))), 'A') ||
        setweight(to_tsvector('simple', f_unaccent(coalesce(description, ''))), 'B')
        ) stored
);

CREATE INDEX idx_products_vn_search ON products_vn USING GIN(search_vector);

INSERT INTO products_vn (name, description) VALUES
('Điện thoại iPhone 16 Pro Max', 'Màn hình lớn, pin trâu, camera chụp đêm siêu nét'),
('Ốp lưng chống sốc cho điện thoại iPhone', 'Chất liệu silicon cao cấp bảo vệ máy khỏi va đập'),
('Bàn phím cơ Keychron K2 Pro', 'Kết nối không dây Bluetooth, hỗ trợ cả macOS và Windows'),
('Chuột không dây Logitech MX Master 3S', 'Thiết kế công thái học, cuộn siêu nhanh, pin dùng 70 ngày'),
('Khóa học PostgreSQL cho Backend', 'Thực hành chuyên sâu về Transaction, Index và tối ưu truy vấn');

SELECT id, name
FROM products_vn
WHERE search_vector @@ websearch_to_tsquery('simple', f_unaccent('dien thoai iphone'));

SELECT id, name
FROM products_vn
WHERE search_vector @@ websearch_to_tsquery('simple', f_unaccent('dien thoai -op'));

CREATE TEXT SEARCH CONFIGURATION vn_simple(COPY = simple);

ALTER TEXT SEARCH CONFIGURATION vn_simple
ALTER MAPPING FOR hword, hword_part, word
    WITH unaccent, simple;

WITH search_query as (
    SELECT websearch_to_tsquery('vn_simple', 'điện thoại iphone') as q
)
SELECT products_vn.id, products_vn.name, ts_rank(search_vector, search_query.q) as rank_score, ts_headline(
                                                       'vn_simple',
                                                       products_vn.description,
                                                       search_query.q,
                                                       'StartSel=<b>, StopSel=</b>, MaxWords=20, MinWords=5'
                                                       )
FROM products_vn CROSS JOIN search_query
WHERE products_vn.search_vector @@ search_query.q
ORDER BY rank_score DESC;

CREATE INDEX idx_products_vn_name_trgm ON products_vn USING gin(f_unaccent(name) gin_trgm_ops);

SELECT name, description FROM products_vn WHERE f_unaccent(name) ILIKE '%' || f_unaccent('điệ') || '%';