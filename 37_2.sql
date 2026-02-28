-- Создание таблиц
DROP TABLE IF EXISTS homework.orders CASCADE;
DROP TABLE IF EXISTS homework.customers CASCADE;

CREATE TABLE IF NOT EXISTS homework.customers (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(100),
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE IF NOT EXISTS homework.orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES homework.customers(id) ON DELETE CASCADE,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount > 0),
    status VARCHAR(50) NOT NULL DEFAULT 'pending'
);

-- 1. Добавление записей
INSERT INTO homework.customers (full_name, email, phone, city) VALUES
    ('Иван Петров', 'ivan@mail.com', '+71234567890', 'Москва'),
    ('Мария Сидорова', 'maria@mail.com', '+79876543210', 'СПб'),
    ('Алексей Иванов', 'alex@mail.com', NULL, 'Казань');

INSERT INTO homework.orders (customer_id, total_amount, status) VALUES
    (1, 15000.00, 'completed'),
    (2, 8000.00, 'pending'),
    (1, 5000.00, 'shipped'),
    (3, 12000.00, 'completed'),
    (2, 3000.00, 'cancelled');

-- 2. Выборка заказов с суммой > 10000
SELECT * FROM homework.orders WHERE total_amount > 10000;

-- 3. Обновление статуса для заказов > 8000
UPDATE homework.orders 
SET status = 'priority' 
WHERE total_amount > 8000 AND status NOT IN ('cancelled', 'completed');

-- Проверка результата
SELECT * FROM homework.orders ORDER BY total_amount DESC;

-- 4. Удаление заказов со статусом cancelled
DELETE FROM homework.orders WHERE status = 'cancelled';

-- Финальная проверка
SELECT 
    c.full_name,
    c.email,
    o.total_amount,
    o.status
FROM homework.customers c
JOIN homework.orders o ON c.id = o.customer_id
ORDER BY c.full_name;