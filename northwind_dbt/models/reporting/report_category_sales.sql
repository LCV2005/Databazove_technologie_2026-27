SELECT
    c.category_id,
    c.category_name,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.quantity) AS units_sold,
    SUM(f.line_total)::numeric(14, 2) AS revenue
FROM {{ ref('fact_order') }} AS f
JOIN {{ ref('dim_product') }} AS p
    ON p.product_id = f.product_id
JOIN {{ ref('dim_category') }} AS c
    ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
