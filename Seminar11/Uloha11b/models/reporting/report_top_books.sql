SELECT
    b.isbn,
    b.title,
    b.author,
    COUNT(*) AS rating_count,
    ROUND(AVG(f.rating)::NUMERIC, 2) AS average_rating
FROM {{ ref('fact_rating') }} AS f
JOIN {{ ref('dim_book') }} AS b
    ON b.isbn = f.isbn
GROUP BY b.isbn, b.title, b.author
ORDER BY rating_count DESC, b.title
LIMIT 10
