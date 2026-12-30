-- Run once on a fresh course copy or immediately after 00_demo.sql.
-- 1. One review per user and product
CREATE TABLE reviews (
    user_id integer REFERENCES users(id),
    product_id integer REFERENCES products(id),
    rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, product_id)
);
SELECT conname, pg_get_constraintdef(oid)
FROM pg_constraint WHERE conrelid = 'reviews'::regclass;

-- 2. A nullable phone number
ALTER TABLE users ADD COLUMN phone_number text;
SELECT id, phone_number FROM users ORDER BY id LIMIT 5;

-- 3. Check existing rows first. If any appear, investigate before continuing.
SELECT id, quantity FROM orders WHERE quantity > 10;
ALTER TABLE orders ADD CONSTRAINT orders_quantity_max_10 CHECK (quantity <= 10);
SELECT pg_get_constraintdef(oid) FROM pg_constraint
WHERE conrelid = 'orders'::regclass AND conname = 'orders_quantity_max_10';

-- 4. Add the lamp and verify the ID returned by this session's sequence.
INSERT INTO products (name, category, price, stock)
VALUES ('Studio Desk Lamp', 'Office', 45.50, 25)
RETURNING id;
SELECT id, name, category, price, stock FROM products
WHERE id = currval(pg_get_serial_sequence('products', 'id'));

-- 5. Without WHERE, every category would get the price increase.
SELECT id, name, price FROM products WHERE category = 'Furniture' ORDER BY id;
UPDATE products SET price = price * 1.10 WHERE category = 'Furniture';
SELECT id, name, price FROM products WHERE category = 'Furniture' ORDER BY id;

-- 6. Only pending orders strictly older than 30 days qualify.
SELECT id, status, created_at FROM orders
WHERE status = 'pending' AND created_at < now() - interval '30 days';
UPDATE orders SET status = 'cancelled'
WHERE status = 'pending' AND created_at < now() - interval '30 days'
RETURNING id, status;
SELECT count(*) AS stale_pending_remaining FROM orders
WHERE status = 'pending' AND created_at < now() - interval '30 days';

-- 7. Demonstrate the foreign key failure without stopping the script.
SELECT p.id, p.name, o.id AS order_id
FROM products p JOIN orders o ON o.product_id = p.id
ORDER BY o.id LIMIT 1;
DO $$
DECLARE
    target_id products.id%TYPE;
    detail_text text;
BEGIN
    SELECT product_id INTO STRICT target_id FROM orders
    WHERE product_id IS NOT NULL ORDER BY id LIMIT 1;
    DELETE FROM products WHERE id = target_id;
    RAISE EXCEPTION 'Unexpected deletion. Undoing the test.';
EXCEPTION WHEN foreign_key_violation THEN
    GET STACKED DIAGNOSTICS detail_text = PG_EXCEPTION_DETAIL;
    RAISE NOTICE 'Expected %: % / %', SQLSTATE, SQLERRM, detail_text;
END $$;
-- Demo error 23503: update or delete on table "products" violates foreign key
-- constraint "orders_product_id_fkey" on table "orders".
-- Referential integrity prevents deletion because an order would point to a missing product.
SELECT p.id, p.name, o.id AS order_id
FROM products p JOIN orders o ON o.product_id = p.id
ORDER BY o.id LIMIT 1;

-- 8. Match the equality filter first, then the requested sort order.
CREATE INDEX orders_status_created_at_idx ON orders (status, created_at);
SELECT pg_get_indexdef('orders_status_created_at_idx'::regclass);
EXPLAIN SELECT * FROM orders WHERE status = 'pending' ORDER BY created_at;

-- 9. The guarded update locks the row and prevents overselling.
SELECT id, stock FROM products WHERE id = 1;
BEGIN;
DO $$
BEGIN
    UPDATE products SET stock = stock - 2 WHERE id = 1 AND stock >= 2;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product 1 is missing or has fewer than two units';
    END IF;
END $$;
INSERT INTO orders (user_id, product_id, quantity, status)
VALUES (1, 1, 2, 'pending')
RETURNING id;
COMMIT;
SELECT id, stock FROM products WHERE id = 1;
SELECT id, user_id, product_id, quantity, status FROM orders
WHERE id = currval(pg_get_serial_sequence('orders', 'id'));
