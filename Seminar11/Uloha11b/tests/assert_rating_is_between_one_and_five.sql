SELECT rating_id, rating
FROM {{ ref('fact_rating') }}
WHERE rating NOT BETWEEN 1 AND 5
