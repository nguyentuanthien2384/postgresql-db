-- BEGIN;
-- SELECT id, name, stock FROM products WHERE id = 1 FOR UPDATE;
--
-- UPDATE products SET stock = stock - 1 WHERE id = 1;
--
-- COMMIT;

-- BEGIN;
-- SELECT id, user_id, status
-- FROM orders
-- WHERE status = 'pending'
-- ORDER BY id ASC
-- FOR UPDATE SKIP LOCKED LIMIT 1;

BEGIN;
SELECT id, stock FROM products
WHERE id = 2 FOR UPDATE;

SELECT id, stock FROM products
WHERE id = 1 FOR UPDATE;