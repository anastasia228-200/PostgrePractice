-- 1. Создание индексов для таблицы homework.orders
-- (используем таблицы из ДЗ урока 38)

-- Индекс для поиска по customer_id
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON homework.orders(customer_id);

-- Индекс для поиска по дате
CREATE INDEX IF NOT EXISTS idx_orders_order_date ON homework.orders(order_date);

-- Индекс для order_items (уже есть внешние ключи, но создадим явно)
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON homework.order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON homework.order_items(product_id);

-- 2. Транзакция для нового заказа
BEGIN;
    -- Добавляем нового клиента
    INSERT INTO homework.customers (full_name, email) 
    VALUES ('Тестовый Клиент', 'test@example.com')
    RETURNING id INTO customer_id; -- В psql нужно объявить переменную
    
    -- Альтернатива с явным id
    WITH new_customer AS (
        INSERT INTO homework.customers (full_name, email) 
        VALUES ('Тестовый Клиент', 'test@example.com')
        RETURNING id
    )
    INSERT INTO homework.orders (customer_id, order_date) 
    SELECT id, NOW() FROM new_customer
    RETURNING id;
    
    -- Добавим товары в заказ (зная order_id)
    -- (в реальном коде order_id возвращается из предыдущего запроса)
COMMIT;

-- 3. Полная транзакция с заказом
BEGIN;
    -- 3.1 Создаем заказ
    INSERT INTO homework.orders (customer_id, order_date) 
    VALUES (1, NOW())
    RETURNING id INTO order_id; -- в psql нужно объявить переменную
    
    -- 3.2 Добавляем позиции
    INSERT INTO homework.order_items (order_id, product_id, quantity, price_per_item) 
    VALUES (1, 1, 1, 80000.00);
    
    INSERT INTO homework.order_items (order_id, product_id, quantity, price_per_item) 
    VALUES (1, 2, 2, 1500.00);
    
    -- 3.3 Обновляем общую сумму заказа
    UPDATE homework.orders 
    SET total_amount = (
        SELECT SUM(quantity * price_per_item) 
        FROM homework.order_items 
        WHERE order_id = 1
    )
    WHERE id = 1;
    
    -- 3.4 Проверяем
    SELECT * FROM homework.orders WHERE id = 1;
    SELECT * FROM homework.order_items WHERE order_id = 1;
    
COMMIT; -- или ROLLBACK при ошибке