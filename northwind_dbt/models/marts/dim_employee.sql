SELECT
    employee_id,
    first_name,
    last_name,
    birth_date,
    photo,
    notes
FROM {{ ref('stg_employees') }}
