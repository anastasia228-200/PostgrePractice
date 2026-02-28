-- Создание структуры "заказы"
DROP TABLE IF EXISTS homework.order_items CASCADE;
DROP TABLE IF EXISTS homework.orders CASCADE;
DROP TABLE IF EXISTS homework.products CASCADE;
DROP TABLE IF EXISTS homework.customers CASCADE;

CREATE TABLE homework.customers (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE homework.products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price > 0)
);

CREATE TABLE homework.orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES homework.customers(id) ON DELETE CASCADE,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount NUMERIC(10,2) DEFAULT 0
);

CREATE TABLE homework.order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES homework.orders(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES homework.products(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price_per_item NUMERIC(10,2) NOT NULL,
    UNIQUE(order_id, product_id)
);

-- Заполнение данными
INSERT INTO homework.customers (full_name, email) VALUES
    ('Иван Петров', 'ivan@mail.com'),
    ('Мария Сидорова', 'maria@mail.com'),
    ('Алексей Иванов', 'alex@mail.com');

INSERT INTO homework.products (name, price) VALUES
    ('Ноутбук', 80000.00),
    ('Мышь', 1500.00),
    ('Клавиатура', 3500.00),
    ('Монитор', 25000.00);

INSERT INTO homework.orders (customer_id, order_date) VALUES
    (1, '2024-01-15'),
    (2, '2024-01-16'),
    (1, '2024-02-01');

INSERT INTO homework.order_items (order_id, product_id, quantity, price_per_item) VALUES
    (1, 1, 1, 80000.00),
    (1, 2, 1, 1500.00),
    (2, 3, 1, 3500.00),
    (2, 4, 1, 25000.00),
    (3, 2, 2, 1500.00),
    (3, 3, 1, 3500.00);

-- 1. Информация о заказах
SELECT 
    o.id AS order_id,
    c.full_name AS customer_name,
    o.order_date,
    SUM(oi.quantity * oi.price_per_item) AS order_total
FROM homework.orders o
JOIN homework.customers c ON o.customer_id = c.id
JOIN homework.order_items oi ON o.id = oi.order_id
GROUP BY o.id, c.full_name, o.order_date
ORDER BY o.order_date;

-- 2. Товары в заказе №1
SELECT 
    p.name AS product_name,
    oi.quantity,
    oi.price_per_item,
    (oi.quantity * oi.price_per_item) AS subtotal
FROM homework.order_items oi
JOIN homework.products p ON oi.product_id = p.id
WHERE oi.order_id = 1;

-- 3. Сумма покупок по каждому клиенту
SELECT 
    c.full_name,
    c.email,
    COUNT(DISTINCT o.id) AS orders_count,
    COALESCE(SUM(oi.quantity * oi.price_per_item), 0) AS total_spent
FROM homework.customers c
LEFT JOIN homework.orders o ON c.id = o.customer_id
LEFT JOIN homework.order_items oi ON o.id = oi.order_id
GROUP BY c.id, c.full_name, c.email
ORDER BY total_spent DESC;

-- 4. Самые популярные товары
SELECT 
    p.name AS product_name,
    SUM(oi.quantity) AS total_sold,
    COUNT(DISTINCT oi.order_id) AS orders_with_product
FROM homework.products p
LEFT JOIN homework.order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name
ORDER BY total_sold DESC;