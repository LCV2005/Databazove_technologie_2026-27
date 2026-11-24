-- Active: 1795515449119@@127.0.0.1@5432@postgres

--CREATE DATABASE movielens_elt;--
CREATE SCHEMA IF NOT EXISTS bronze;
\set ON_ERROR_STOP ON \ENCODING UTF8

CREATE  TABLE IF NOT EXISTS bronze.ratings(
    id TEXT,
    user_id TEXT,
    movie_id TEXT,
    rating Text,
    rated_at TEXT,
    _sourced_file TEXT DEFAULT "ratings.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.users(
    id TEXT,
    age TEXT,
    gender TEXT,
    occupation Text,
    zip_code TEXT,
    _sourced_file TEXT DEFAULT "users.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.movies(
    id TEXT,
    title TEXT,
    release_year TEXT,
    _sourced_file TEXT DEFAULT "movies.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.occupations(
    id TEXT,
    name TEXT,
    _sourced_file TEXT DEFAULT "occupations.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.generes_movies(
    id TEXT,
    movie_id TEXT,
    genre_id TEXT,
    _sourced_file TEXT DEFAULT "genres_movies.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.genres(
    id TEXT,
    name TEXT,
    _sourced_file TEXT DEFAULT "genres.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.occupations(
    id TEXT,
    name TEXT,
    _sourced_file TEXT DEFAULT "occupations.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE  TABLE IF NOT EXISTS bronze.age_group(
    id TEXT,
    name TEXT,
    _sourced_file TEXT DEFAULT "age_group.cvs",
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

BEGIN;

TRUNCATE bronze.ratings,bronze.age_group,bronze.occupations,bronze.genres,bronze.generes_movies,bronze.movies,bronze.users;

\COPY bronze.occupations(id,name) FROM "data/ocupations.csv" WITH (FORMAT CSV,HEADER TRUE);
\COPY bronze.age_group(id,name) FROM "data/age_group.csv" WITH (FORMAT CSV,HEADER TRUE);
\COPY bronze.genres(id,name) FROM "data/genres.csv" WITH (FORMAT CSV,HEADER TRUE);
\COPY bronze.genre_movies(id,movie_id,genre_id) FROM "data/genre_movies.csv" WITH (FORMAT CSV,HEADER TRUE);
\COPY bronze.movies(id,title,release_year) FROM "data/movies.csv" WITH (FORMAT CSV,HEADER TRUE);
\COPY bronze.ratings(id,user_id,mivie_id,rating,rated_at) FROM "data/ratings.csv" WITH (FORMAT CSV,HEADER TRUE);
\COPY bronze.users(id,age,gender,occupation_id,zip_code) FROM "data/users.csv" WITH (FORMAT CSV,HEADER TRUE);


COMMIT;