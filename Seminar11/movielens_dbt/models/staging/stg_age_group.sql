SELECT
    TRIM(id)::INT AS age_group_id,
    TRIM(name) AS name
FROM {{ source('bronze', 'age_group') }}