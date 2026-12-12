-- Yêu cầu đã cài extension unaccent và tạo cấu hình vn_simple
CREATE EXTENSION IF NOT EXISTS unaccent;

-- 1. Bảng Users: Dùng BIGINT IDENTITY, hỗ trợ Soft Delete + Partial Unique Index
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- Email không được trùng (không phân biệt hoa/thường) với user đang hoạt động
CREATE UNIQUE INDEX idx_users_active_lower_email 
ON users (LOWER(email)) 
WHERE deleted_at IS NULL;

-- 2. Bảng Products: Dùng NUMERIC cho tiền, JSONB cho specs, Generated Column cho FTS Tiếng Việt
CREATE TABLE products (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    price NUMERIC(14, 2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    specs JSONB NOT NULL DEFAULT '{}'::jsonb,
    search_vector TSVECTOR GENERATED ALWAYS AS (
        setweight(to_tsvector('vn_simple', coalesce(name, '')), 'A') ||
        setweight(to_tsvector('vn_simple', coalesce(specs ->> 'brand', '')), 'B')
    ) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Bảng Orders: Dùng VARCHAR + CHECK thay cho ENUM để dễ Migration
CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_code VARCHAR(30) NOT NULL UNIQUE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' 
        CHECK (status IN ('pending', 'paid', 'shipping', 'completed', 'cancelled')),
    total_amount NUMERIC(14, 2) NOT NULL CHECK (total_amount >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Bảng Order Items: Lưu snapshot giá tại thời điểm mua
CREATE TABLE order_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(14, 2) NOT NULL CHECK (unit_price >= 0)
);