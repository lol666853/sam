-- 1. All admins
SELECT email, full_name
FROM users
WHERE role = 'admin';

-- 2. Affordable electronics
SELECT name, price
FROM products
WHERE category = 'Electronics' AND price < 50
ORDER BY price ASC, id ASC;

-- 3. The newest accounts
SELECT email, created_at
FROM users
ORDER BY created_at DESC NULLS LAST, id DESC
LIMIT 10;

-- 4. Keyboards only
SELECT name, category, price
FROM products
WHERE name LIKE '%Keyboard%'
ORDER BY name ASC, id ASC;

-- 5. Names starting with A
SELECT full_name, email
FROM users
WHERE full_name LIKE 'A%';

-- 6. Cheapest furniture
SELECT name, price
FROM products
WHERE category = 'Furniture'
ORDER BY price ASC, id ASC
LIMIT 5;

-- 7. Mid-range products, including both endpoints
SELECT name, category, price
FROM products
WHERE price BETWEEN 100 AND 200
ORDER BY price DESC, id ASC
LIMIT 10;

-- 8. Second page of expensive products
-- Skip the first five rows and return the next five.
SELECT name, price
FROM products
ORDER BY price DESC NULLS LAST, id ASC
LIMIT 5 OFFSET 5;

-- 9. Keys
-- orders.user_id would typically reference users.id.
-- As a primary key, users.id is unique and never null, so each value
-- identifies exactly one account even if the user's email changes.
