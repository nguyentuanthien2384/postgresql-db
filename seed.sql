DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE categories (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    parent_id BIGINT REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    category_id BIGINT REFERENCES categories(id) ON DELETE SET NULL,
    name VARCHAR(200) NOT NULL,
    price NUMERIC(12, 2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    attributes JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE order_items (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0)
);

INSERT INTO users (full_name, email, phone) VALUES
('Nguyễn Văn An', 'an.nguyen@example.com', '0901234567'),
('Trần Thị Bình', 'binh.tran@example.com', '0912345678'),
('Lê Minh Cường', 'cuong.le@example.com', NULL),
('Phạm Thu Dung', 'dung.pham@example.com', '0987654321'),
('Hoàng Quốc Em', 'em.hoang@example.com', NULL);

INSERT INTO categories (id, name, parent_id) VALUES
(1, 'Thiết bị điện tử', NULL),
(2, 'Laptop', 1),
(3, 'Điện thoại', 1),
(4, 'Phụ kiện', NULL),
(5, 'Bàn phím cơ', 4);

SELECT setval(pg_get_serial_sequence('categories', 'id'), (SELECT MAX(id) FROM categories));

INSERT INTO products (category_id, name, price, stock, attributes) VALUES
(2, 'MacBook Pro 14 M4', 42000000.00, 15, '{"ram": "16GB", "ssd": "512GB", "color": "Space Black"}'),
(2, 'ThinkPad X1 Carbon Gen 12', 38500000.00, 10, '{"ram": "32GB", "ssd": "1TB", "os": "Linux"}'),
(3, 'iPhone 16 Pro', 28900000.00, 25, '{"storage": "256GB", "color": "Natural Titanium"}'),
(3, 'Samsung Galaxy S24 Ultra', 26500000.00, 20, '{"storage": "256GB", "pen": true}'),
(5, 'Keychron Q1 Pro', 4200000.00, 40, '{"switch": "Brown", "layout": "75%", "wireless": true}'),
(5, 'HHKB Professional Hybrid', 7500000.00, 8, '{"switch": "Topre", "layout": "60%"}');

INSERT INTO orders (user_id, status, total_amount, created_at) VALUES
(1, 'completed', 46200000.00, NOW() - INTERVAL '10 days'),
(1, 'pending',   28900000.00, NOW() - INTERVAL '2 days'),
(2, 'completed', 38500000.00, NOW() - INTERVAL '5 days'),
(3, 'cancelled',  7500000.00, NOW() - INTERVAL '3 days'),
(4, 'completed', 30700000.00, NOW() - INTERVAL '1 day');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 42000000.00),
(1, 5, 1,  4200000.00),
(2, 3, 1, 28900000.00),
(3, 2, 1, 38500000.00),
(4, 6, 1,  7500000.00),
(5, 4, 1, 26500000.00),
(5, 5, 1,  4200000.00);
