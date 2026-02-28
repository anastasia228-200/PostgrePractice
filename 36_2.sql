-- 1. Создание таблицы homework.movies
CREATE SCHEMA IF NOT EXISTS homework;

CREATE TABLE IF NOT EXISTS homework.movies (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    genre VARCHAR(30) NOT NULL CHECK (genre IN ('action','comedy','drama','sci-fi','horror')),
    release_date DATE NOT NULL,
    rating NUMERIC(3,1) NOT NULL CHECK (rating >= 0 AND rating <= 10),
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL CHECK (deleted_at >= created_at),
    UNIQUE(title, release_date)
);

-- 2. Вставка корректных записей
INSERT INTO homework.movies (title, genre, release_date, rating, duration_minutes) 
VALUES ('Inception', 'sci-fi', '2010-07-16', 8.8, 148);

INSERT INTO homework.movies (title, genre, release_date, rating, duration_minutes) 
VALUES ('The Dark Knight', 'action', '2008-07-18', 9.0, 152);

-- 3. Ошибочный INSERT (нарушает CHECK genre)
INSERT INTO homework.movies (title, genre, release_date, rating, duration_minutes) 
VALUES ('Wrong Genre', 'thriller', '2023-01-01', 5.0, 120);
-- Будет ошибка: new row for relation "movies" violates check constraint "movies_genre_check"

-- 3. Ошибочный INSERT (нарушает CHECK rating)
INSERT INTO homework.movies (title, genre, release_date, rating, duration_minutes) 
VALUES ('Bad Rating', 'drama', '2023-01-01', 11.0, 120);
-- Будет ошибка: new row for relation "movies" violates check constraint "movies_rating_check"

-- 3. Ошибочный INSERT (нарушает UNIQUE(title, release_date))
INSERT INTO homework.movies (title, genre, release_date, rating, duration_minutes) 
VALUES ('Inception', 'sci-fi', '2010-07-16', 8.5, 148);
-- Будет ошибка: duplicate key value violates unique constraint "movies_title_release_date_key"