SELECT
    NULLIF(TRIM(occupation_id), '')::INTEGER AS occupation_id,
    NULLIF(TRIM(name), '') AS occupation_name
FROM {{ source('bronze', 'occupations') }}
