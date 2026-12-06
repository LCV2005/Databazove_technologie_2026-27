SELECT
    categoryid::integer AS category_id,
    TRIM(categoryname) AS category_name,
    description
FROM {{ source('bronze', 'categories') }}
