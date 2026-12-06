WITH weekly_summary AS (
    SELECT 
        employee_id,
        YEARWEEK(meeting_date, 3) AS yr_wk,
        SUM(duration_hours) AS total_duration
    FROM meetings
    GROUP BY employee_id, YEARWEEK(meeting_date, 3)
    HAVING SUM(duration_hours) > 20
),
overbooked_counts AS (
    SELECT 
        employee_id,
        COUNT(*) AS meeting_heavy_weeks
    FROM weekly_summary
    GROUP BY employee_id
    HAVING COUNT(*) >= 2
)
SELECT 
    e.employee_id,
    e.employee_name,
    e.department,
    o.meeting_heavy_weeks
FROM overbooked_counts o
JOIN employees e ON o.employee_id = e.employee_id
ORDER BY o.meeting_heavy_weeks DESC, e.employee_name ASC;
