WITH rating_times AS (
    SELECT DISTINCT rated_at::TIME AS full_time
    FROM {{ ref('stg_ratings') }}
    WHERE rated_at IS NOT NULL
)
SELECT
    TO_CHAR(full_time, 'HH24MISS')::INTEGER AS time_key,
    full_time,
    EXTRACT(HOUR FROM full_time)::SMALLINT AS hour_number,
    EXTRACT(MINUTE FROM full_time)::SMALLINT AS minute_number
FROM rating_times
