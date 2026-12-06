{% snapshot snap_users %}
    {{
        config(
            target_schema='history',
            unique_key='user_id',
            strategy='check',
            check_cols=[
                'first_name',
                'last_name',
                'age',
                'gender',
                'occupation_id',
                'education_id'
            ]
        )
    }}

    SELECT
        NULLIF(TRIM(user_id), '')::INTEGER AS user_id,
        NULLIF(TRIM(first_name), '') AS first_name,
        NULLIF(TRIM(last_name), '') AS last_name,
        CASE
            WHEN TRIM(age) ~ '^[0-9]+$' THEN NULLIF(TRIM(age), '')::SMALLINT
            ELSE NULL
        END AS age,
        INITCAP(NULLIF(TRIM(gender), '')) AS gender,
        NULLIF(TRIM(occupation_id), '')::INTEGER AS occupation_id,
        NULLIF(TRIM(education_id), '')::INTEGER AS education_id
    FROM {{ source('bronze', 'users') }}
    WHERE NULLIF(TRIM(user_id), '') IS NOT NULL
{% endsnapshot %}
