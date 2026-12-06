SELECT
    od.order_detail_id,
    o.order_id,
    TO_CHAR(o.order_date, 'YYYYMMDD')::integer AS date_key,
    o.customer_id,
    o.employee_id,
    o.shipper_id,
    p.product_id,
    od.quantity,
    p.unit_price,
    (od.quantity * p.unit_price)::numeric(12, 2) AS line_total
FROM {{ ref('stg_orderdetails') }} AS od
JOIN {{ ref('stg_orders') }} AS o
    ON o.order_id = od.order_id
JOIN {{ ref('dim_product') }} AS p
    ON p.product_id = od.product_id
