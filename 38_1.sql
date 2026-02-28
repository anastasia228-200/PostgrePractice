-- Шаг 1. Подготовка данных (таблицы из урока 37 уже существуют)
-- Добавим еще данных для наглядности

INSERT INTO store.categories (name) VALUES ('Спорттовары');
INSERT INTO store.categories (name) VALUES ('Игрушки');

INSERT INTO store.products (name, price, category_id, stock_quantity) VALUES
    ('Мяч футбольный', 2500.00, 4, 20),
    ('Конструктор Lego', 4500.00, 5, 15),
    ('Беговые кроссовки', 6500.00, 4, 10);

-- Шаг 2. INNER JOIN
SELECT 
    p.name AS product_name,
    p.price,
    c.name AS category_name
FROM store.products p
INNER JOIN store.categories c ON p.category_id = c.id
ORDER BY c.name, p.name;

-- Шаг 3. LEFT JOIN (все товары, даже без категории)
INSERT INTO store.products (name, price, stock_quantity) 
VALUES ('Товар без категории', 1000.00, 5);

SELECT 
    p.name AS product_name,
    p.price,
    c.name AS category_name
FROM store.products p
LEFT JOIN store.categories c ON p.category_id = c.id
ORDER BY c.name NULLS LAST;

-- Шаг 4. Агрегация с GROUP BY
SELECT 
    c.name AS category_name,
    COUNT(p.id) AS product_count,
    AVG(p.price) AS avg_price,
    SUM(p.stock_quantity) AS total_stock
FROM store.categories c
LEFT JOIN store.products p ON c.id = p.category_id
GROUP BY c.id, c.name
ORDER BY product_count DESC;

-- Шаг 5. Фильтрация с HAVING
SELECT 
    c.name AS category_name,
    COUNT(p.id) AS product_count,
    AVG(p.price) AS avg_price
FROM store.categories c
LEFT JOIN store.products p ON c.id = p.category_id
GROUP BY c.id, c.name
HAVING COUNT(p.id) > 2
ORDER BY product_count DESC;