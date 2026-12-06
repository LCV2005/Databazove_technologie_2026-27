SELECT
    d.year_number,
    COUNT(*) AS rating_count,
    ROUND(AVG(f.rating)::NUMERIC, 2) AS average_rating
FROM {{ ref('fact_rating') }} AS f
JOIN {{ ref('dim_date') }} AS d
    ON d.date_key = f.date_key
GROUP BY d.year_number
