WITH cleaned AS (
    SELECT
        NULLIF(TRIM(isbn), '') AS isbn,
        NULLIF(TRIM(title), '') AS title,
        NULLIF(TRIM(author), '') AS author,
        CASE
            WHEN TRIM(year) ~ '^[0-9]{4}$' THEN
                CASE
                    WHEN TRIM(year)::INTEGER BETWEEN 1000 AND EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER
                        THEN TRIM(year)::SMALLINT
                    ELSE NULL
                END
            ELSE NULL
        END AS publication_year,
        NULLIF(TRIM(publisher), '') AS publisher
    FROM {{ source('bronze', 'books') }}
),
deduplicated AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY isbn
            ORDER BY title NULLS LAST, author NULLS LAST, publication_year NULLS LAST, publisher NULLS LAST
        ) AS row_number
    FROM cleaned
    WHERE isbn IS NOT NULL
)
SELECT isbn, title, author, publication_year, publisher
FROM deduplicated
WHERE row_number = 1
