SELECT
    isbn,
    title,
    author,
    publication_year,
    publisher
FROM {{ ref('stg_books') }}
