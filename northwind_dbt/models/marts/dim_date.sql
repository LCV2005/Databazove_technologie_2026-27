WITH order_dates AS (
    SELECT DISTINCT order_date
    FROM {{ ref('stg_orders') }}
)
SELECT
    TO_CHAR(order_date, 'YYYYMMDD')::integer AS date_key,
    order_date AS full_date,
    EXTRACT(DAY FROM order_date)::smallint AS day_of_month,
    EXTRACT(ISODOW FROM order_date)::smallint AS day_of_week,
    TRIM(TO_CHAR(order_date, 'Day')) AS day_name,
    EXTRACT(MONTH FROM order_date)::smallint AS month_number,
    TRIM(TO_CHAR(order_date, 'Month')) AS month_name,
    EXTRACT(QUARTER FROM order_date)::smallint AS quarter_number,
    EXTRACT(YEAR FROM order_date)::smallint AS year_number
FROM order_dates
