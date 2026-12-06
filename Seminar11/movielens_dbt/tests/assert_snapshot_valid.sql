SELECT user_id, dbt_valid_from, dbt_valid_to
FROM {{ ref('snap_users') }}
WHERE dbt_valid_to < dbt_valid_from
