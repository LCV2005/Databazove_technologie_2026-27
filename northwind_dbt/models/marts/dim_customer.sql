SELECT
    customer_id,
    customer_name,
    contact_name,
    address,
    city,
    postal_code,
    country
FROM {{ ref('stg_customers') }}
