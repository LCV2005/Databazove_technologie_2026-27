SELECT
    u.dbt_scd_id AS user_key,
    u.user_id,
    u.first_name,
    u.last_name,
    u.age,
    u.gender,
    u.occupation_id,
    o.occupation_name,
    u.education_id,
    e.education_name,
    u.dbt_valid_from AS valid_from,
    u.dbt_valid_to AS valid_to,
    (u.dbt_valid_to IS NULL) AS is_current
FROM {{ ref('snap_users') }} AS u
LEFT JOIN {{ ref('dim_occupation') }} AS o
    ON o.occupation_id = u.occupation_id
LEFT JOIN {{ ref('dim_education') }} AS e
    ON e.education_id = u.education_id
