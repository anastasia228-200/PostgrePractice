-- Шаг 1. Подготовка данных (создание таблиц)
CREATE SCHEMA IF NOT EXISTS store;

DROP TABLE IF EXISTS store.products;
DROP TABLE IF EXISTS store.categories;

CREATE TABLE IF NOT EXISTS store.categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS store.products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price > 0),
    category_id INTEGER REFERENCES store.categories(id) ON DELETE SET NULL,
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Шаг 2. INSERT
INSERT INTO store.categories (name, description) 
VALUES ('Электроника', 'Товары категории электроника');

INSERT INTO store.categories (name, description) 
VALUES ('Книги', 'Печатные и электронные книги');

INSERT INTO store.categories (name) 
VALUES ('Одежда');

INSERT INTO store.products (name, price, category_id, stock_quantity) 
VALUES ('Смартфон X', 50000.00, 1, 10);

INSERT INTO store.products (name, price, category_id, stock_quantity) 
VALUES ('Ноутбук Pro', 120000.00, 1, 5);

INSERT INTO store.products (name, price, category_id, stock_quantity) 
VALUES ('Роман "Война и мир"', 800.00, 2, 50);

INSERT INTO store.products (name, price, category_id, stock_quantity) 
VALUES ('Футболка', 1500.00, 3, 100);

-- Вставка нескольких записей одним запросом
INSERT INTO store.products (name, price, category_id, stock_quantity) VALUES 
    ('Наушники', 3000.00, 1, 30),
    ('Планшет', 30000.00, 1, 8);

-- Шаг 3. SELECT
-- Все товары
SELECT * FROM store.products;

-- Конкретные столбцы
SELECT name, price FROM store.products;

-- С фильтром
SELECT name, price FROM store.products WHERE price < 10000;

-- С сортировкой
SELECT name, price FROM store.products ORDER BY price DESC;

-- Шаг 4. UPDATE
-- Обновление конкретного товара
UPDATE store.products 
SET price = 48000.00 
WHERE name = 'Смартфон X';

-- Увеличение цены для категории
UPDATE store.products 
SET price = price * 1.1 
WHERE category_id = (SELECT id FROM store.categories WHERE name = 'Электроника');

-- Массовое обновление
UPDATE store.products 
SET stock_quantity = stock_quantity + 5 
WHERE stock_quantity < 20;

-- Шаг 5. DELETE
-- Удаление товара с low stock
DELETE FROM store.products WHERE name = 'Планшет' AND stock_quantity = 8;

-- Удаление категории (проверка внешнего ключа)
DELETE FROM store.categories WHERE name = 'Одежда';
-- category_id в products станет NULL благодаря ON DELETE SET NULL