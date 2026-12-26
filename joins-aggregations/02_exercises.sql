-- 1. Who ordered what
SELECT o.id, u.email, p.name, o.quantity
FROM orders AS o
JOIN users AS u ON u.id = o.user_id
JOIN products AS p ON p.id = o.product_id
ORDER BY o.id;

-- 2. Sorted by order day in the session time zone
SELECT o.id, u.email, p.name, o.quantity, o.created_at::date AS order_day
FROM orders AS o
JOIN users AS u ON u.id = o.user_id
JOIN products AS p ON p.id = o.product_id
ORDER BY order_day, o.id;

-- 3. Users who never ordered
SELECT u.email
FROM users AS u
LEFT JOIN orders AS o ON o.user_id = u.id
WHERE o.id IS NULL
ORDER BY u.email;

-- 4. Orders per status
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC, status;

-- 5. Revenue by category across all statuses, including cancelled orders
SELECT p.category, SUM(p.price * o.quantity) AS total_revenue
FROM products AS p
JOIN orders AS o ON o.product_id = p.id
GROUP BY p.category
ORDER BY total_revenue DESC, p.category;

-- 6. Top five customers by items ordered
SELECT u.email, SUM(o.quantity) AS total_items
FROM users AS u
JOIN orders AS o ON o.user_id = u.id
GROUP BY u.id, u.email
ORDER BY total_items DESC, u.email
LIMIT 5;

-- 7. Categories above the catalog average, including unsold products
SELECT category
FROM products
GROUP BY category
HAVING AVG(price) > (SELECT AVG(price) FROM products)
ORDER BY category;

-- 8. Frequent buyers by number of orders
SELECT u.email, COUNT(*) AS order_count
FROM users AS u
JOIN orders AS o ON o.user_id = u.id
GROUP BY u.id, u.email
HAVING COUNT(*) > 40
ORDER BY order_count DESC, u.email;

-- 9. Products with no orders of any status
SELECT p.name
FROM products AS p
LEFT JOIN orders AS o ON o.product_id = p.id
WHERE o.id IS NULL
ORDER BY p.name;

