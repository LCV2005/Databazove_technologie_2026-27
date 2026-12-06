SELECT
    employeeid::integer AS employee_id,
    TRIM(lastname) AS last_name,
    TRIM(firstname) AS first_name,
    birthdate::date AS birth_date,
    photo,
    notes
FROM {{ source('bronze', 'employees') }}
