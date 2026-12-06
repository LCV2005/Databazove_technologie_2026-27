SELECT
    e.education_name,
    COUNT(*) AS rating_count,
    ROUND(AVG(f.rating)::NUMERIC, 2) AS average_rating
FROM {{ ref('fact_rating') }} AS f
JOIN {{ ref('dim_user') }} AS u
    ON u.user_key = f.user_key
JOIN {{ ref('dim_education') }} AS e
    ON e.education_id = u.education_id
GROUP BY e.education_id, e.education_name
