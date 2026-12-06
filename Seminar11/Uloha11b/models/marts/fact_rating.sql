SELECT
    r.rating_id,
    r.isbn,
    u.user_key,
    TO_CHAR(r.rated_at::DATE, 'YYYYMMDD')::INTEGER AS date_key,
    TO_CHAR(r.rated_at::TIME, 'HH24MISS')::INTEGER AS time_key,
    r.rating,
    r.rated_at
FROM {{ ref('stg_ratings') }} AS r
JOIN {{ ref('dim_book') }} AS b
    ON b.isbn = r.isbn
JOIN {{ ref('dim_user') }} AS u
    ON u.user_id = r.user_id
   AND u.is_current
WHERE r.rated_at IS NOT NULL
