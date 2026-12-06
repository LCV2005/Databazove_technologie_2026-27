SELECT
    source_row_id AS rating_id,
    NULLIF(TRIM(isbn), '') AS isbn,
    NULLIF(TRIM(user_id), '')::INTEGER AS user_id,
    NULLIF(TRIM(rating), '')::SMALLINT AS rating,
    NULLIF(TRIM(datetime), '')::TIMESTAMP AS rated_at
FROM {{ source('bronze', 'ratings') }}
