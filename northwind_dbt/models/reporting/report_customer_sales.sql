SELECT
    c.customer_id,
    c.customer_name,
    c.country,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.line_total)::numeric(14, 2) AS revenue
FROM {{ ref('fact_order') }} AS f
JOIN {{ ref('dim_customer') }} AS c
    ON c.customer_id = f.customer_id
GROUP BY c.customer_id, c.customer_name, c.country
