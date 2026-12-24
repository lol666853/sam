-- Optional practice data. Run in a fresh session before exercises.sql.
-- Temporary tables disappear when the connection closes.
CREATE TEMP TABLE users (
    id integer PRIMARY KEY, email text, hashed_password text,
    full_name text, role text, created_at timestamp
);

INSERT INTO users (id, email, full_name, role, created_at)
SELECT n, 'user' || n || '@example.com',
       CASE n WHEN 1 THEN 'Asha' WHEN 2 THEN 'Arun' ELSE 'Member ' || n END,
       CASE WHEN n IN (1, 12) THEN 'admin' ELSE 'member' END,
       DATE '2026-01-01' + (n - 1)
FROM generate_series(1, 12) AS n;

CREATE TEMP TABLE products (
    id integer PRIMARY KEY, name text, category text, description text,
    price numeric(10,2), stock integer, created_at timestamp
);

INSERT INTO products (id, name, category, price) VALUES
    (1, 'USB Keyboard', 'Electronics', 49.99),
    (2, 'Mouse', 'Electronics', 20),
    (3, 'Compact Keyboard', 'Electronics', 50),
    (4, 'Stool', 'Furniture', 40),
    (5, 'Chair', 'Furniture', 100),
    (6, 'Desk', 'Furniture', 200),
    (7, 'Sofa', 'Furniture', 600),
    (8, 'Shelf', 'Furniture', 150),
    (9, 'Bench', 'Furniture', 150),
    (10, 'Monitor', 'Electronics', 300),
    (11, 'Printer', 'Office', 210),
    (12, 'Tablet', 'Electronics', 400),
    (13, 'Laptop', 'Electronics', 900);
