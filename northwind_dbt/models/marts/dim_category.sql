SELECT
    category_id,
    category_name,
    description
FROM {{ ref('stg_categories') }}
