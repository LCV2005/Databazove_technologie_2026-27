\set ON_ERROR_STOP on
CREATE SCHEMA IF NOT EXISTS gold;

-- DIM_USER
CREATE TABLE IF NOT EXISTS gold.dim_user (
    user_sk INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- surrogate key
    user_id INT NOT NULL UNIQUE,
    gender CHAR(1) NOT NULL CHECK (gender IN ('M', 'F')),
    zip_code VARCHAR(10),
    age_group VARCHAR(20) NOT NULL,
    occupation VARCHAR(50) NOT NULL
);

-- DIM_MOVIE
CREATE TABLE IF NOT EXISTS gold.dim_movie (
    movie_sk INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    movie_id INT NOT NULL UNIQUE,
    title VARCHAR(200) NOT NULL,
    release_year INT,
    genre_name VARCHAR(200) NOT NULL -- všetky žánre budú v jednom texte
);

-- BRIDGE_MOVIE_GENRE
CREATE TABLE IF NOT EXISTS gold.bridge_movie_genre (
    movie_sk INT NOT NULL REFERENCES gold.dim_movie (movie_sk),
    genre_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (movie_sk, genre_name)
);

-- DIM_DATE
CREATE TABLE IF NOT EXISTS gold.dim_date (
    date_id INT PRIMARY KEY,
    rated_at DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INT NOT NULL
);

-- DIM_TIME
CREATE TABLE IF NOT EXISTS gold.dim_time (
    time_id INT PRIMARY KEY,
    rated_time TIME NOT NULL UNIQUE,
    hour INT NOT NULL,
    minute INT NOT NULL,
    second INT NOT NULL,
    time_of_day VARCHAR(10) NOT NULL
);

-- FACT_RATING
CREATE TABLE IF NOT EXISTS gold.fact_rating (
    rating_id INT PRIMARY KEY,
    user_sk INT NOT NULL REFERENCES gold.dim_user (user_sk),
    movie_sk INT NOT NULL REFERENCES gold.dim_movie (movie_sk),
    date_id INT NOT NULL REFERENCES gold.dim_date (date_id),
    time_id INT NOT NULL REFERENCES gold.dim_time (time_id),
    rating NUMERIC(2, 1) NOT NULL CHECK (rating BETWEEN 1 AND 5),
    rating_count INT NOT NULL, -- pocet vsetkych hodnoteni filmu
    rating_percentage INT NOT NULL -- hodnotenie v percentach
);

-- indexy na cudzie kľúče vo faktoch, postgre nevytvára automaticky
CREATE INDEX IF NOT EXISTS idx_fact_rating_user_sk ON gold.fact_rating (user_sk);
CREATE INDEX IF NOT EXISTS idx_fact_rating_movie_sk ON gold.fact_rating (movie_sk);
CREATE INDEX IF NOT EXISTS idx_fact_rating_date_id ON gold.fact_rating (date_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_time_id ON gold.fact_rating (time_id);

-- psql -h localhost -U postgres -d movielens_elt -f 3_transform.sql
BEGIN;

-- restart identity
TRUNCATE 
    gold.fact_rating,
    gold.bridge_movie_genre,
    gold.dim_user,
    gold.dim_movie,
    gold.dim_date,
    gold.dim_time
RESTART IDENTITY;

-- DIM_USER
INSERT INTO gold.dim_user (
    user_id,
    gender,
    zip_code,
    age_group,
    occupation
)
SELECT 
    u.user_id, 
    u.gender, 
    u.zip_code, 
    COALESCE(a.name, 'unknown'), 
    COALESCE(o.name, 'unknown')
FROM silver.stg_users u
    LEFT JOIN silver.stg_age_group a ON a.age_group_id = u.age
    LEFT JOIN silver.stg_occupations o ON o.occupation_id = u.occupation_id
ORDER BY u.user_id;

-- DIM_MOVIE
INSERT INTO gold.dim_movie (
    movie_id,
    title,
    release_year,
    genre_name
)
SELECT 
    m.movie_id, 
    m.title, 
    m.release_year, 
    COALESCE(g.genre_name, 'unknown')
FROM silver.stg_movies m
    LEFT JOIN (
        SELECT 
            gm.movie_id, 
            STRING_AGG(g.name, ', ' ORDER BY g.name) AS genre_name
        FROM silver.stg_genres_movies gm
            JOIN silver.stg_genres g ON g.genre_id = gm.genre_id
        GROUP BY gm.movie_id
    ) g ON g.movie_id = m.movie_id
ORDER BY m.movie_id;

-- BRIDGE_MOVIE_GENRE
INSERT INTO gold.bridge_movie_genre (movie_sk, genre_name)
SELECT DISTINCT
    dm.movie_sk,
    g.name
FROM silver.stg_genres_movies gm
    JOIN silver.stg_genres g ON g.genre_id = gm.genre_id
    JOIN gold.dim_movie dm ON dm.movie_id = gm.movie_id;

-- DIM_DATE vygenerujeme vsetky dni
INSERT INTO gold.dim_date
SELECT 
    TO_CHAR(d, 'YYYYMMDD')::INT AS date_id, 
    d::DATE AS rated_at, 
    EXTRACT(day FROM d)::INT AS day,
    EXTRACT(month FROM d)::INT AS month, 
    EXTRACT(year FROM d)::INT AS year,
    EXTRACT(isodow FROM d)::INT AS day_of_week, 
    TRIM(TO_CHAR(d, 'Day')) AS day_name,
    EXTRACT(week FROM d)::INT AS week, 
    TRIM(TO_CHAR(d, 'Month')) AS month_name,
    EXTRACT(quarter FROM d)::INT AS quarter
FROM GENERATE_SERIES(
    (SELECT MIN(rated_at)::DATE FROM silver.stg_ratings),
    (SELECT MAX(rated_at)::DATE FROM silver.stg_ratings),
    INTERVAL '1 day'
) AS gs(d);

-- DIM_TIME
INSERT INTO gold.dim_time
SELECT 
    (sec / 3600) * 10000 + ((sec / 60) % 60) * 100 + sec % 60 AS time_id,
    make_time(
        sec / 3600,
        (sec / 60) % 60,
        sec % 60
    ) AS rated_time,
    sec / 3600 AS hour,
    (sec / 60) % 60 AS minute,
    sec % 60 AS second,
    CASE
        WHEN sec / 3600 BETWEEN 5 AND 11  THEN 'morning'
        WHEN sec / 3600 BETWEEN 12 AND 17 THEN 'afternoon'
        WHEN sec / 3600 BETWEEN 18 AND 21 THEN 'evening'
        ELSE 'night'
    END AS time_of_day
FROM GENERATE_SERIES(0, 86399) AS gs(sec);

-- FACT_RATING
INSERT INTO gold.fact_rating (
    rating_id, 
    user_sk, 
    movie_sk, 
    date_id, 
    time_id, 
    rating, 
    rating_count, 
    rating_percentage
)
SELECT 
    r.rating_id, 
    du.user_sk, 
    dm.movie_sk, 
    TO_CHAR(r.rated_at, 'YYYYMMDD')::INT, 
    TO_CHAR(r.rated_at, 'HH24MISS')::INT, 
    r.rating,
    COUNT(*) OVER (PARTITION BY r.movie_id),
    ROUND((r.rating / 5.0) * 100)::INT
FROM silver.stg_ratings r 
    JOIN gold.dim_user du ON du.user_id = r.user_id
    JOIN gold.dim_movie dm ON dm.movie_id = r.movie_id;

COMMIT;
