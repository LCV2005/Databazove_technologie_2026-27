--CREATE SCHEMA if not EXISTS silver;--

CREATE VIEW silver.stg_users AS
SELECT
    TRIM(id)::INT AS user_id,
    TRIM(age)::INT AS age,
    UPPER(TRIM(geder))::INT AS gender,
    TRIM(occupation_id)::INT AS occupation_id,
    TRIM(zip_code)::INT AS zip_code,
FROM bronze.users;

CREATE VIEW sileve.stg_movies AS
SELECT
    TRIM(id)::INT AS movie_id,
    TRIM(title)::INT AS title,
    TRIM(release_year)::INT AS release_year,
FROM bronze.movies;

CREATE VIEW sileve.stg_ratings AS
SELECT
    TRIM(id)::INT AS rating_id,
    TRIM(user_id)::INT AS user_id,
    TRIM(movie_id)::INT AS movie_id,
    TRIM(rating)::NUMERIC(2,1) AS rating,
    TRIM(rated_at)::TIMESTAMP AS rated_at,
    
FROM bronze.ratings;

CREATE VIEW sileve.stg_age_group AS
SELECT
    TRIM(id)::INT AS age_group_id,
    TRIM(user_id)::INT AS user_id,
    
FROM bronze.age_group;

CREATE VIEW sileve.stg_genres AS
SELECT
    TRIM(id)::INT AS genre_id,
    TRIM(name)::INT AS name,
    
FROM bronze.genre;

CREATE VIEW sileve.stg_genres_movies AS
SELECT
    TRIM(id)::INT AS genre_moveie_id,
    TRIM(movie_id)::INT AS movie_id,
    TRIM(name)::INT AS name,
    
FROM bronze.age_group;

SELECT * FROM silver.stg_movies ORDER BY movie_id limit 10