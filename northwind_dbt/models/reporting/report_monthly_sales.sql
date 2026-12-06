SELECT
    d.year_number,
    d.month_number,
    DATE_TRUNC('month', d.full_date)::date AS month_start,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.quantity) AS units_sold,
    SUM(f.line_total)::numeric(14, 2) AS revenue
FROM {{ ref('fact_order') }} AS f
JOIN {{ ref('dim_date') }} AS d
    ON d.date_key = f.date_key
GROUP BY d.year_number, d.month_number, DATE_TRUNC('month', d.full_date)::date
