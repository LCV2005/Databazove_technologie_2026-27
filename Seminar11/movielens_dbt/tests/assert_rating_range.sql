SELECT rating_id, rating
FROM {{ ref('fact_rating') }}
WHERE rating < 1 OR rating > 5
