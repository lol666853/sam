-- Optional. Run once in a fresh session with no existing temporary tables.
CREATE TEMP TABLE users (
    id serial PRIMARY KEY, email text UNIQUE, hashed_password text,
    full_name text, role text, created_at timestamptz DEFAULT now()
);

CREATE TEMP TABLE products (
    id serial PRIMARY KEY, name text, category text, description text,
    price numeric(10,2), stock integer, created_at timestamptz DEFAULT now()
);

CREATE TEMP TABLE orders (
    id serial PRIMARY KEY, user_id integer REFERENCES users(id),
    product_id integer REFERENCES products(id), quantity integer,
    status text, created_at timestamptz
);

INSERT INTO users (email, role)
SELECT 'buyer' || n || '@example.com', 'member'
FROM generate_series(1, 6) AS n;

INSERT INTO products (name, category, price) VALUES
    ('Mouse', 'Electronics', 20),
    ('Desk', 'Furniture', 100),
    ('Pen', 'Office', 2);

-- Buyer 1 has 41 orders, buyer 2 has 40. Only the Pen order is cancelled.
INSERT INTO orders (user_id, product_id, quantity, status, created_at)
SELECT CASE WHEN n <= 41 THEN 1 WHEN n <= 81 THEN 2 ELSE n - 79 END,
       CASE WHEN n = 85 THEN 3 ELSE 1 + n % 2 END,
       CASE WHEN n = 82 THEN 50 ELSE 1 END,
       CASE WHEN n = 85 THEN 'cancelled'
            ELSE (ARRAY['pending','paid','shipped','delivered'])[1 + n % 4] END,
       TIMESTAMPTZ '2026-05-10 12:00:00+00' - n * INTERVAL '1 hour'
FROM generate_series(1, 85) AS n;

