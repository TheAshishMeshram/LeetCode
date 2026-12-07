WITH ranked AS (
    SELECT 
        user_id,
        event_date,
        event_type,
        plan_name,
        monthly_amount,
        ROW_NUMBER() OVER (
            PARTITION BY user_id 
            ORDER BY event_date DESC, event_id DESC
        ) AS rn
    FROM subscription_events
),
user_stats AS (
    SELECT 
        user_id,
        MIN(event_date) AS start_date,
        MAX(event_date) AS last_event_date,
        MAX(CASE WHEN rn = 1 THEN event_type END) AS last_event,
        MAX(CASE WHEN rn = 1 THEN plan_name END) AS current_plan,
        MAX(CASE WHEN rn = 1 THEN monthly_amount END) AS current_monthly_amount,
        MAX(monthly_amount) AS max_historical_amount,
        MAX(CASE WHEN event_type = 'downgrade' THEN 1 ELSE 0 END) AS has_downgrade
    FROM ranked
    GROUP BY user_id
)
SELECT 
    user_id,
    current_plan,
    current_monthly_amount,
    max_historical_amount,
    DATEDIFF(last_event_date, start_date) AS days_as_subscriber
FROM user_stats
WHERE last_event <> 'cancel'
  AND has_downgrade = 1
  AND current_monthly_amount < max_historical_amount * 0.5
  AND DATEDIFF(last_event_date, start_date) >= 60
ORDER BY days_as_subscriber DESC, user_id ASC;
