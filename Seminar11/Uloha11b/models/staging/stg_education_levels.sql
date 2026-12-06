SELECT
    NULLIF(TRIM(education_id), '')::INTEGER AS education_id,
    NULLIF(TRIM(name), '') AS education_name
FROM {{ source('bronze', 'education_levels') }}
