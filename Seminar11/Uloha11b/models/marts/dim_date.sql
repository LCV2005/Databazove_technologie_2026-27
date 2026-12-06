WITH rating_dates AS (
    SELECT DISTINCT rated_at::DATE AS full_date
    FROM {{ ref('stg_ratings') }}
    WHERE rated_at IS NOT NULL
)
SELECT
    TO_CHAR(full_date, 'YYYYMMDD')::INTEGER AS date_key,
    full_date,
    EXTRACT(DAY FROM full_date)::SMALLINT AS day_of_month,
    EXTRACT(ISODOW FROM full_date)::SMALLINT AS day_of_week,
    TRIM(TO_CHAR(full_date, 'Day')) AS day_name,
    EXTRACT(MONTH FROM full_date)::SMALLINT AS month_number,
    TRIM(TO_CHAR(full_date, 'Month')) AS month_name,
    EXTRACT(QUARTER FROM full_date)::SMALLINT AS quarter_number,
    EXTRACT(YEAR FROM full_date)::SMALLINT AS year_number
FROM rating_dates
