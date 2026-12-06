SELECT
    movie_id,
    title,
    release_year
FROM {{ ref('stg_movies') }}