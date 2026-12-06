SELECT occupation_id, occupation_name
FROM {{ ref('stg_occupations') }}
