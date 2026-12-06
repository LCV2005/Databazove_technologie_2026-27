SELECT
    r.rating_id,
    r.user_id,
    r.movie_id,
    d.date_id,
    t.time_id,
    r.rating,
    r.rated_at
FROM {{ ref('stg_ratings') }} r
JOIN {{ ref('dim_date') }} d
    ON d.full_date = r.rated_at::DATE
JOIN {{ ref('dim_time') }} t
    ON t.full_time = DATE_TRUNC('second', r.rated_at)::TIME
JOIN {{ ref('dim_user') }} u
    ON u.user_id = r.user_id
JOIN {{ ref('dim_movie') }} m
    ON m.movie_id = r.movie_id