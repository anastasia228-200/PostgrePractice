-- Шаг 1. Подготовка данных (большая таблица)
CREATE SCHEMA IF NOT EXISTS test;

DROP TABLE IF EXISTS test.users CASCADE;

CREATE TABLE IF NOT EXISTS test.users (
    id SERIAL PRIMARY KEY,
    login VARCHAR(100) NOT NULL,
    email VARCHAR(200) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    age INTEGER,
    city VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP
);

-- Генерация тестовых данных (10 000 записей)
INSERT INTO test.users (login, email, first_name, last_name, age, city, created_at, last_login)
SELECT 
    'user' || gs,
    'user' || gs || '@mail.com',
    'FirstName' || gs,
    'LastName' || gs,
    18 + (gs % 50),
    CASE (gs % 5)
        WHEN 0 THEN 'Москва'
        WHEN 1 THEN 'СПб'
        WHEN 2 THEN 'Казань'
        WHEN 3 THEN 'Екатеринбург'
        ELSE 'Новосибирск'
    END,
    NOW() - (gs || ' days')::INTERVAL,
    CASE WHEN gs % 2 = 0 THEN NOW() - (gs || ' hours')::INTERVAL ELSE NULL END
FROM generate_series(1, 10000) gs;

-- Шаг 2. Поиск без индекса (проверяем время выполнения)
EXPLAIN ANALYZE SELECT * FROM test.users WHERE email = 'user5000@mail.com';

-- Шаг 3. Создание индекса
CREATE INDEX idx_users_email ON test.users(email);

-- Шаг 4. Поиск с индексом
EXPLAIN ANALYZE SELECT * FROM test.users WHERE email = 'user5000@mail.com';

-- Шаг 5. Составной индекс
CREATE INDEX idx_users_city_age ON test.users(city, age);

-- Поиск по составному индексу
EXPLAIN ANALYZE SELECT * FROM test.users WHERE city = 'Москва' AND age BETWEEN 25 AND 35;

-- Шаг 6. Транзакции (ACID)

-- 6.1 COMMIT (успешная транзакция)
BEGIN;
    UPDATE test.users SET last_login = NOW() WHERE id = 1;
    INSERT INTO test.users (login, email, first_name, last_name, age, city) 
    VALUES ('newuser', 'new@mail.com', 'New', 'User', 30, 'Москва');
COMMIT;

-- 6.2 ROLLBACK (отмена транзакции)
BEGIN;
    UPDATE test.users SET age = age + 1 WHERE city = 'Москва';
    -- Проверяем, что обновилось
    SELECT COUNT(*) FROM test.users WHERE city = 'Москва' AND age > 30;
    -- Отменяем
ROLLBACK;

-- После ROLLBACK данные вернулись
SELECT COUNT(*) FROM test.users WHERE city = 'Москва' AND age > 30;

-- 6.3 SAVEPOINT (точка сохранения)
BEGIN;
    UPDATE test.users SET last_login = NOW() WHERE city = 'Казань';
    
    SAVEPOINT after_kazan_update;
    
    UPDATE test.users SET age = age + 10 WHERE city = 'Казань';
    
    -- Проверяем результат
    SELECT city, age FROM test.users WHERE city = 'Казань' LIMIT 5;
    
    -- Откатываем только изменение возраста
    ROLLBACK TO SAVEPOINT after_kazan_update;
    
    -- Проверяем: last_login обновился, age - нет
    SELECT city, age, last_login FROM test.users WHERE city = 'Казань' LIMIT 5;
    
COMMIT;