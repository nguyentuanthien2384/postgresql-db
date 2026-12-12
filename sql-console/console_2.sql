-- CREATE TEMP TABLE time_demo
-- (
--     ts_no_tz TIMESTAMP,
--     ts_with_tz TIMESTAMPTZ
-- )

-- SET TIME ZONE 'Asia/Ho_Chi_Minh';
-- INSERT INTO time_demo VALUES(now(), now());

-- SET TIME ZONE 'America/New_York';
-- SELECT * FROM time_demo;

-- INSERT INTO products(category_id, name, price, stock)
-- VALUES(2, 'Laptop', -500000, 10);

-- INSERT INTO users(full_name, email)
-- VALUES ('MY USER', 'an.nguyen@example.com')

-- DELETE FROM users WHERE id = 1;

-- BEGIN;
-- DELETE FROM orders WHERE id  = 1;
-- SELECT * FROM order_items WHERE order_id = 1;
-- ROLLBACK;

-- CREATE TABLE user_profiles (
--     user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
--     avatar_url TEXT,
--     bio TEXT,
--     date_of_birth DATE
-- )

-- INSERT INTO products(category_id, name, price, stock)
-- VALUES
--     (5, 'San pham B', 353100, 15),
--     (5, 'San pham C', 500000, 10);

-- SELECT * FROM products WHERE id = 10;

-- UPDATE products SET  stock = stock - 1
-- WHERE id = 10;

-- DELETE  FROM  products WHERE id = 10;

-- INSERT INTO products(category_id, name, price, stock)
-- VALUES
--     (5, 'San pham C', 500000, 10)
-- RETURNING id, name, price, stock, category_id;

-- DELETE FROM products WHERE id = 11
-- RETURNING *;

-- INSERT INTO users(full_name, email, phone)
-- VALUES ('NEWUSER', 'an.nguyen@example.com', '0111')
-- ON CONFLICT (email) DO NOTHING;

-- INSERT INTO users(full_name, email, phone)
-- VALUES ('New User', 'an.nguyen@example.com', '01111'),
--        ('New User 2', 'user2@example.com', '02222')
-- ON CONFLICT (email)
-- DO UPDATE SET
--     full_name = EXCLUDED.full_name,
--     phone = EXCLUDED.phone
-- RETURNING id, full_name, email, phone;

-- SELECT id, name AS product_name, price FROM products;

-- SELECT DISTINCT status, user_id from orders

-- SELECT * FROM products WHERE id <> 5

-- SELECT * FROM orders
-- WHERE status NOT IN('completed', 'pending')

-- SELECT * FROM products WHERE price BETWEEN 50000 AND 3000000

-- SELECT * FROM orders WHERE created_at >= '2026-12-01' AND created_at < '2026-12-08'

-- SELECT * FROM products WHERE name ILIKE '%iphone%'

-- SELECT * FROM users WHERE full_name ILIKE '%user%' OR email ILIKE '%user%'

-- SELECT * FROM products ORDER BY name DESC

-- SELECT * FROM users ORDER BY phone DESC NULLS LAST

-- SELECT * FROM products LIMIT 3 OFFSET 1

-- SELECT id, name, price * 0.9 AS sale_price
-- FROM products
-- WHERE price * 0.9 < 2000000

--CTE

-- SELECT * FROM users WHERE phone IS distinct from '01111';

-- SELECT * FROM users WHERE phone IS NOT NULL

-- SELECT name, price || 'Chưa update' FROM products

-- SELECT name, COALESCE(price, 0) as price_display
-- FROM products;

-- SELECT name, price / NULLIF(stock, 0)
-- FROM products;

-- SELECT id, name
-- FROM categories
-- WHERE id NOT IN (SELECT parent_id FROM categories WHERE parent_id IS NOT NULL)

-- SELECT id, name FROM categories as c
-- WHERE NOT EXISTS (
--     SELECT 1 FROM categories as child WHERE child.parent_id = c.id
-- )

-- SELECT orders.*, users.full_name
-- FROM orders
-- INNER JOIN users
-- ON orders.user_id = users.id
-- ORDER BY orders.id

-- SELECT users.*, orders.id as order_id, orders.status
-- FROM users
-- LEFT JOIN orders
-- ON users.id = orders.user_id AND orders.status = 'completed'
-- ORDER BY users.id

-- SELECT children.id, children.name as category_name,
--        COALESCE(parent.name, 'Danh mục gốc') as parent_category
-- FROM categories as children
-- LEFT JOIN categories as parent
-- ON children.parent_id = parent.id
-- ORDER BY children.id

-- SELECT orders.id as order_id,
--        users.full_name,
--        products.name as product_name,
--        order_items.quantity,
--        order_items.unit_price
-- FROM orders
-- INNER JOIN users
-- ON orders.user_id = users.id
-- INNER JOIN order_items
-- ON orders.id = order_items.order_id
-- INNER JOIN products
-- ON order_items.product_id = products.id
-- ORDER BY orders.id, products.id

-- SELECT
--     COUNT(*) as total_orders,
--     COUNT(DISTINCT user_id) as unique_customers,
--     COALESCE(SUM(total_amount), 0) as total,
--     ROUND(AVG(total_amount), 2) as avg_order,
--     MIN(created_at) as first_order_at,
--     MAX(created_at) as last_order_at
-- FROM orders;

-- SELECT status,
--        count(*) AS order_count,
--        SUM(total_amount) as total_amount
-- FROM orders
-- GROUP BY status;
--
-- SELECT users.*, COUNT(orders.id) as order_count, COALESCE(SUM(orders.total_amount), 0) as total
-- FROM users
-- LEFT JOIN orders
-- ON users.id =orders.user_id
-- GROUP BY users.id
-- ORDER BY total DESC

-- SELECT users.*, COUNT(orders.id) as completed_orders, SUM(orders.total_amount) as total
-- FROM users
-- INNER JOIN orders
-- ON users.id = orders.user_id
-- WHERE orders.status = 'completed'
-- GROUP BY users.id
-- HAVING SUM(orders.total_amount) > 40000000
-- ORDER BY total DESC

-- SELECT
--     COUNT(*) AS total_orders,
--     COUNT(*) FILTER(WHERE status = 'completed') AS  completed_orders,
--     COUNT(*) FILTER(WHERE status = 'cancelled') AS  cancelled_orders,
--     SUM(total_amount) FILTER ( WHERE status = 'completed' ) as net_total
-- FROM orders

-- SELECT * FROM products
-- WHERE price > (SELECT AVG(price) FROM products)

-- SELECT * FROM products
-- WHERE id IN (SELECT user_id FROM orders WHERE status = 'completed')

-- SELECT ROUND(AVG(user_total), 2) as avg_customer
-- FROM (
--     SELECT user_id, SUM(total_amount) as user_total
-- FROM orders
-- WHERE status = 'completed'
-- GROUP BY user_id
--      ) as customer_totals

-- SELECT *, (
--     SELECT COUNT(*) FROM orders WHERE users.id =orders.user_id
--     ) as total_orders
-- FROM users

-- SELECT *
-- FROM users
-- WHERE id IN (
--     SELECT user_id FROM orders WHERE status = 'completed'
--     );
--
-- SELECT  *
-- FROM users
-- WHERE EXISTS(
--     SELECT 1 FROM orders WHERE orders.user_id = users.id AND orders.status = 'completed'
-- )

-- SELECT id, total_amount as total FROM orders WHERE status = 'completed'
-- UNION
-- SELECT id, total_amount FROM orders WHERE status = 'pending'

-- SELECT 'NEW_USER' as event_type,
--        id as ref_id,
--        full_name AS description,
--        created_at
-- FROM users
-- UNION ALL
-- SELECT 'NEW ORDER',
--        id,
--        'Trạng tha đơn hàng: ' || status,
--        created_at
-- FROM orders
-- ORDER BY created_at DESC;

-- (SELECT 'Đắt nhất' AS group_label, id, name, price
-- FROM products
-- ORDER BY price DESC
-- LIMIT 2)
-- UNION ALL (
-- SELECT 'Rẻ nhất' AS group_label, id, name, price
-- FROM products
-- ORDER BY price ASC
-- LIMIT 2
-- )
-- WITH customer_spending AS (
--     SELECT user_id, SUM(total_amount) as total_spent
--         FROM orders
--         WHERE status = 'completed'
--         GROUP BY user_id
-- ), avg_spending AS (
--     SELECT AVG(total_spent) AS avg_total
--     FROM customer_spending
-- )
-- SELECT users.full_name, total_table.total_spent
-- FROM users
-- INNER JOIN customer_spending as total_table ON users.id = total_table.user_id
-- CROSS JOIN avg_spending
-- WHERE total_table.total_spent > avg_spending.avg_total
-- ORDER BY total_table.total_spent DESC;

-- BEGIN;
-- WITH cancel_orders AS NOT MATERIALIZED (
--     UPDATE orders
--     SET status = 'cancelled'
--     WHERE status = 'pending'
--            AND created_at < NOW() - INTERVAL  '1 day'
--            RETURNING id AS order_id, user_id, total_amount
-- )
-- SELECT cancel_orders.order_id, users.full_name, users.email, cancel_orders.total_amount
-- FROM cancel_orders
-- INNER JOIN users ON users.id = cancel_orders.user_id;
-- ROLLBACK;

-- WITH RECURSIVE category_tree AS (
--     SELECT id, name, parent_id, 1 AS depth, name::TEXT AS full_path
--     FROM categories
--     WHERE parent_id IS NULL
--
--     UNION ALL
--
--     SELECT categories.id, categories.name, categories.parent_id, category_tree.depth + 1 AS depth,
--            category_tree.full_path || ' > ' || categories.name AS full_path
--     FROM categories
--     INNER JOIN category_tree ON categories.parent_id = category_tree.id
-- )
-- SELECT id, name, depth, full_path
-- FROM category_tree
-- ORDER BY full_path

-- WITH RECURSIVE comments_tree AS (
--     SELECT id, post_id, content, parent_id, 1 AS depth, content AS full_path
--     FROM comments
--     WHERE parent_id IS NULL
--
--     UNION ALL
--
--     SELECT comments.id, comments.post_id, comments.content, comments.parent_id, comments_tree.depth + 1 AS depth,
--            comments_tree.full_path || ' > ' || comments.content AS full_path
--     FROM comments
--     INNER JOIN comments_tree ON comments.parent_id = comments_tree.id
-- )
-- SELECT id, post_id, content, depth, full_path
-- FROM comments_tree
-- ORDER BY full_path

-- WITH RECURSIVE breadcrumb AS (
--     SELECT id, name, parent_id, 1 AS level
--     FROM categories
--     WHERE id = 5
--
--     UNION ALL
--
--     SELECT categories.id, categories.name, categories.parent_id, breadcrumb.level + 1
--     FROM categories
--     INNER JOIN breadcrumb ON categories.id = breadcrumb.parent_id
-- )
-- SELECT id, name, level
-- FROM breadcrumb
-- ORDER BY level DESC

-- WITH RECURSIVE category_tree AS (
--     SELECT id, name, parent_id, 1 AS depth, name::TEXT AS full_path
--     FROM categories
--     WHERE parent_id IS NULL
--
--     UNION ALL
--
--     SELECT categories.id, categories.name, categories.parent_id, category_tree.depth + 1 AS depth,
--            category_tree.full_path || ' > ' || categories.name AS full_path
--     FROM categories
--     INNER JOIN category_tree ON categories.parent_id = category_tree.id
-- )
-- CYCLE id SET is_cycle USING path_ids
-- SELECT id, name, depth, full_path, path_ids
-- FROM category_tree
-- ORDER BY full_path

-- WITH ranked_orders AS (
--     SELECT id AS order_id,
--            user_id,
--            status,
--            total_amount,
--            created_at,
--             ROW_NUMBER() OVER (
--                 PARTITION BY user_id
--                 ORDER BY created_at DESC, id DESC
--             )  AS rn
--     FROM orders
-- )
-- SELECT order_id, user_id, status, total_amount, created_at
-- FROM ranked_orders
-- WHERE rn <= 3

-- SELECT DISTINCT ON (user_id)
--     id AS order_id, user_id, status, total_amount, created_at
-- FROM orders
-- ORDER BY user_id, created_at DESC, id DESC

-- SELECT
--     user_id,
--     id AS order_id,
--     created_at,
--     total_amount,
--     LAG(total_amount, 1, 0) OVER (
--         PARTITION BY user_id
--         ORDER BY created_at ASC
--         ) AS prev_order_amount,
--     total_amount - LAG(total_amount) OVER (
--         PARTITION BY user_id
--         ORDER BY created_at ASC
--         ) AS amount_diff
-- FROM orders
-- ORDER BY user_id ASC, created_at ASC

-- SELECT
--     id as order_id,
--     created_at::DATE as order_date,
--     total_amount,
--     user_id,
--     (total_amount /
--     SUM(total_amount) OVER (
-- --         PARTITION BY user_id
-- --         ORDER BY created_at ASC, id ASC
--         ) * 100) AS running_total
-- FROM orders
-- WHERE status = 'completed'
-- ORDER BY created_at ASC, id ASC;

-- CREATE OR REPLACE VIEW view_order_details AS
--     SELECT orders.id as order_id,
--         users.full_name,
--         orders.status,
--         order_items.quantity,
--         order_items.unit_price,
--         (order_items.quantity * order_items.unit_price) as line_total,
--         orders.created_at
--     FROM orders
--     INNER JOIN users
--     ON orders.user_id = users.id
--     INNER JOIN order_items
--     ON orders.id = order_items.order_id
--     INNER JOIN products
--     ON order_items.product_id = products.id;
--
-- SELECT * FROM view_order_details WHERE status = 'completed'

-- CREATE MATERIALIZED VIEW mv_category AS
-- SELECT
--     categories.id as category_id,
--     categories.name as category_name,
--     COUNT(DISTINCT orders.id) as total_orders,
--     SUM(order_items.quantity) as total_items_sold,
--     SUM(order_items.quantity * order_items.unit_price) as total
-- FROM categories
-- LEFT JOIN products
-- ON categories.id = products.category_id
-- LEFT JOIN order_items
-- ON products.id = order_items.product_id
-- LEFT JOIN orders ON order_items.order_id = orders.id
-- GROUP BY categories.id, categories.name;
--
-- CREATE UNIQUE INDEX idx_mv_category
-- ON mv_category(category_id);
--
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_category;
--
-- SELECT * FROM mv_category ORDER BY total DESC

-- CREATE OR REPLACE FUNCTION calc_discount_price(price NUMERIC, discount_rate INT)
-- RETURNS NUMERIC
-- LANGUAGE plpgsql
-- AS $$
-- BEGIN
--     IF discount_rate < 0 OR discount_rate > 100 THEN
--         RAISE EXCEPTION 'Phần trăm giảm giá không hợp lệ: %', discount_rate;
--     END IF;
--     RETURN ROUND(price * (100 - discount_rate) / 100, 2);
-- END;
-- $$;
--
-- SELECT *, calc_discount_price(price, 200) AS promo_price FROM products;

-- CREATE OR REPLACE PROCEDURE sp_cancel_order(_order_id BIGINT)
-- LANGUAGE plpgsql
-- AS $$
-- DECLARE current_status VARCHAR(30);
--     BEGIN
--     SELECT status INTO current_status
--     FROM orders
--     WHERE id = _order_id;
--
--     IF NOT FOUND THEN
--         RAISE EXCEPTION 'KHÔNG TÌM THẤY ĐƠN HÀNG CÓ ID: %', _order_id;
--     END IF;
--
--     IF current_status = 'cancelled' THEN
--         RAISE NOTICE 'Đơn hàng % đ bị huy trước đó', _order_id;
--         RETURN;
--     END IF;
--
--     UPDATE orders
--     SET status = 'cancelled'
--     WHERE id = _order_id;
--
--     UPDATE products
--     SET stock = products.stock + order_items.quantity
--     FROM order_items
--     WHERE order_items.order_id = _order_id AND products.id = public.order_items.product_id;
--
--     COMMIT; -- Chốt
--
--     RAISE NOTICE 'Đã hủy đơn hàng % và hoàn kho thành công', _order_id;
--     END;
-- $$;
--
-- CALL sp_cancel_order(2);

-- CREATE OR REPLACE FUNCTION set_updated_at()
-- RETURNS TRIGGER
-- LANGUAGE plpgsql
-- AS $$
--     BEGIN
--         NEW.updated_at = now();
--         RETURN NEW;
--     END;
-- $$;
--
-- CREATE TRIGGER trigger_products_updated_at
--     BEFORE UPDATE ON products
--     FOR EACH ROW EXECUTE FUNCTION
--     set_updated_at();
--
-- UPDATE products SET name = 'Ahihi'
-- WHERE id = 9;

-- CREATE OR REPLACE FUNCTION log_product_price_change()
-- RETURNS TRIGGER
-- LANGUAGE plpgsql
-- as
--     $$
--         BEGIN
--             IF OLD.price IS DISTINCT FROM NEW.price THEN
--                 INSERT INTO product_price_logs (product_id, old_price, new_price)
--                 VALUES (NEW.id, OLD.price, NEW.price);
--             end if;
--             RETURN old;
--         end;
--     $$;
--
-- -- DROP TRIGGER trigger_log_product_price_change ON products;
-- CREATE TRIGGER trigger_log_product_price_change
--     AFTER UPDATE OF price ON products
--     FOR EACH ROW
--     EXECUTE FUNCTION log_product_price_change();

-- BEGIN;
-- INSERT INTO orders(user_id, status, total_amount)
-- VALUES (1, 'pending', 420000);
-- UPDATE products SET stock = stock - 5 WHERE id = 1;
-- COMMIT;

-- BEGIN;
-- UPDATE users SET phone = '01112' WHERE id = 3;
--
-- SAVEPOINT after_update_user;
--
-- UPDATE products SET price = 1000 WHERE id = 1;
--
-- ROLLBACK TO SAVEPOINT after_update_user;
--
-- SELECT id, full_name, phone FROM users WHERE id = 3;
--
-- COMMIT;

-- BEGIN;
-- SELECT id, name, stock FROM products
-- WHERE id = 1;
-- -- Lệnh
-- SELECT id, name, stock FROM products
-- WHERE id = 1;

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT id, name, stock FROM products
    WHERE id = 1;
COMMIT;



