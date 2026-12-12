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