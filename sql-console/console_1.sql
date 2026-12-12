SELECT 'users' AS table_name, COUNT(*) FROM users
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'products', COUNT(*) from products
UNION ALL
SELECT 'orders', COUNT(*) from orders
UNION ALL
SELECT 'order_items', COUNT(*) from order_items