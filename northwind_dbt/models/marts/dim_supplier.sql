SELECT
    supplier_id,
    supplier_name,
    contact_name,
    address,
    city,
    postal_code,
    country,
    phone
FROM {{ ref('stg_suppliers') }}
