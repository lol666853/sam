-- Optional demo only. Keep this connection open for 01_exercises.sql.
SET search_path TO pg_temp;
CREATE TEMP TABLE users (
    id serial PRIMARY KEY, email text UNIQUE, hashed_password text,
    full_name text, role text, created_at timestamptz DEFAULT now()
);
CREATE TEMP TABLE products (
    id serial PRIMARY KEY, name text, category text, description text,
    price numeric(10,2), stock integer CHECK (stock >= 0),
    created_at timestamptz DEFAULT now()
);
CREATE TEMP TABLE orders (
    id serial PRIMARY KEY, user_id integer NOT NULL REFERENCES users(id),
    product_id integer NOT NULL REFERENCES products(id),
    quantity integer NOT NULL CHECK (quantity > 0),
    status text NOT NULL, created_at timestamptz DEFAULT now()
);
INSERT INTO users (email) VALUES ('student@example.com');
INSERT INTO products (name, category, price, stock)
VALUES ('Desk', 'Furniture', 100, 8), ('Pen', 'Office', 2, 10);
INSERT INTO orders (user_id, product_id, quantity, status, created_at)
VALUES (1, 1, 1, 'pending', now() - interval '31 days'),
       (1, 2, 1, 'pending', now() - interval '29 days'),
       (1, 1, 1, 'paid', now() - interval '45 days');
SELECT * FROM users;
SELECT * FROM products;
SELECT * FROM orders;
