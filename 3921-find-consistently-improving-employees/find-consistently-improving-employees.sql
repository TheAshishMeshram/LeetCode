WITH ranked AS (
    SELECT
        employee_id,
        rating,
        ROW_NUMBER() OVER (
            PARTITION BY employee_id
            ORDER BY review_date DESC
        ) AS rn
    FROM performance_reviews
),
last_three AS (
    SELECT
        employee_id,
        MAX(CASE WHEN rn = 1 THEN rating END) AS rating1,
        MAX(CASE WHEN rn = 2 THEN rating END) AS rating2,
        MAX(CASE WHEN rn = 3 THEN rating END) AS rating3,
        COUNT(*) AS review_count
    FROM ranked
    WHERE rn <= 3
    GROUP BY employee_id
)
SELECT
    e.employee_id,
    e.name,
    rating1 - rating3 AS improvement_score
FROM last_three l
JOIN employees e
    ON l.employee_id = e.employee_id
WHERE review_count = 3
  AND rating1 > rating2
  AND rating2 > rating3
ORDER BY improvement_score DESC, e.name;
