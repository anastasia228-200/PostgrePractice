-- Шаг 1. Создание схемы
CREATE SCHEMA IF NOT EXISTS shop;

-- Шаг 2. Создание таблицы клиентов
CREATE TABLE IF NOT EXISTS shop.clients(
    id SERIAL PRIMARY KEY,
    name text NOT NULL,
    email varchar(250) UNIQUE NOT NULL,
    phone VARCHAR(30),
    additional_phone VARCHAR(30),
    birthday DATE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP CHECK (deleted_at >= created_at)
);

-- Шаг 3. Переименование схемы
ALTER SCHEMA shop RENAME TO store;

-- Шаг 4. Добавление столбца address
ALTER TABLE store.clients ADD COLUMN address TEXT;

-- Шаг 4 (продолжение). Изменение типа столбца
ALTER TABLE store.clients ALTER COLUMN address TYPE VARCHAR(300);

-- Шаг 5. Удаление столбца additional_phone
ALTER TABLE store.clients DROP COLUMN additional_phone;

-- Шаг 6. Установка ограничения NOT NULL
ALTER TABLE store.clients ALTER COLUMN phone SET NOT NULL;

-- Шаг 6. Снятие ограничения NOT NULL
ALTER TABLE store.clients ALTER COLUMN phone DROP NOT NULL;

-- Шаг 6. Добавление ограничения UNIQUE
ALTER TABLE store.clients ADD CONSTRAINT users_phone_unique UNIQUE (phone);

-- Шаг 6. Удаление ограничения UNIQUE
ALTER TABLE store.clients DROP CONSTRAINT users_phone_unique;