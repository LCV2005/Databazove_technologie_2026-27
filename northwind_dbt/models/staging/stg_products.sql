SELECT
    productid::integer AS product_id,
    TRIM(productname) AS product_name,
    supplierid::integer AS supplier_id,
    categoryid::integer AS category_id,
    TRIM(unit) AS unit,
    price::numeric(10, 2) AS unit_price
FROM {{ source('bronze', 'products') }}
