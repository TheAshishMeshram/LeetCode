WITH RECURSIVE hierarchy AS (
    SELECT
        employee_id,
        employee_name,
        manager_id,
        salary,
        1 AS level
    FROM Employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.employee_id,
        e.employee_name,
        e.manager_id,
        e.salary,
        h.level + 1
    FROM Employees e
    JOIN hierarchy h
        ON e.manager_id = h.employee_id
),
descendants AS (
    SELECT
        employee_id AS manager_id,
        employee_id AS descendant_id,
        salary
    FROM Employees

    UNION ALL

    SELECT
        d.manager_id,
        e.employee_id,
        e.salary
    FROM descendants d
    JOIN Employees e
        ON e.manager_id = d.descendant_id
),
team_stats AS (
    SELECT
        manager_id,
        COUNT(*) - 1 AS team_size,
        SUM(salary) AS budget
    FROM descendants
    GROUP BY manager_id
)
SELECT
    h.employee_id,
    h.employee_name,
    h.level,
    COALESCE(t.team_size, 0) AS team_size,
    COALESCE(t.budget, h.salary) AS budget
FROM hierarchy h
LEFT JOIN team_stats t
    ON h.employee_id = t.manager_id
ORDER BY h.level, budget DESC, h.employee_name;