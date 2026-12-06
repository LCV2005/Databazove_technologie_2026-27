SELECT
    TRIM(id)::INT AS genre_id,
    TRIM(name) AS name
FROM {{ source('bronze', 'genres') }}