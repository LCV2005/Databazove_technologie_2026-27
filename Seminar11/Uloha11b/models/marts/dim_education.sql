SELECT education_id, education_name
FROM {{ ref('stg_education_levels') }}
