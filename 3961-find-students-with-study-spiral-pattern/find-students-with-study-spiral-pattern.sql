WITH ranked_sessions AS (
    SELECT
        student_id,
        session_id,
        subject,
        session_date,
        hours_studied,

        ROW_NUMBER() OVER (
            PARTITION BY student_id
            ORDER BY session_date, session_id
        ) AS rn,

        LAG(session_date) OVER (
            PARTITION BY student_id
            ORDER BY session_date, session_id
        ) AS prev_date

    FROM study_sessions
),

student_stats AS (
    SELECT
        student_id,
        COUNT(*) AS total_sessions,
        COUNT(DISTINCT subject) AS cycle_length,
        SUM(hours_studied) AS total_study_hours,
        SUM(
            CASE
                WHEN DATEDIFF(session_date, prev_date) > 2
                THEN 1
                ELSE 0
            END
        ) AS gap_count
    FROM ranked_sessions
    GROUP BY student_id
),

valid_students AS (
    SELECT *
    FROM student_stats
    WHERE cycle_length >= 3
      AND total_sessions >= 2 * cycle_length
      AND total_sessions % cycle_length = 0
      AND gap_count = 0
),

pattern_check AS (
    SELECT
        r.student_id,
        COUNT(*) AS matched_sessions
    FROM ranked_sessions r
    JOIN valid_students v
        ON r.student_id = v.student_id
    JOIN ranked_sessions first_cycle
        ON first_cycle.student_id = r.student_id
       AND first_cycle.rn =
           MOD(r.rn - 1, v.cycle_length) + 1
       AND first_cycle.subject = r.subject
    GROUP BY r.student_id
    HAVING COUNT(*) = MAX(v.total_sessions)
)

SELECT
    s.student_id,
    s.student_name,
    s.major,
    v.cycle_length,
    v.total_study_hours
FROM valid_students v
JOIN pattern_check p
    ON v.student_id = p.student_id
JOIN students s
    ON s.student_id = v.student_id
ORDER BY
    v.cycle_length DESC,
    v.total_study_hours DESC;