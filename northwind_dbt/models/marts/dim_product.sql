SELECT
    product_id,
    product_name,
    supplier_id,
    category_id,
    unit,
    unit_price
FROM {{ ref('stg_products') }}
