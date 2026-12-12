BEGIN;
UPDATE products SET stock = 10
WHERE id = 1;
COMMIT;