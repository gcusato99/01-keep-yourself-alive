-- Grain: one first-observed weekly cohort x one eligible calendar activity week.
-- Weeks start Sunday; the last sample week (2021-01-31) is incomplete.
-- Week 0 is cohort enrollment, not evidence of returning behavior.
CREATE OR REPLACE VIEW gold.mart_customer_retention AS
WITH user_cohorts AS (
    SELECT user_key,
        DATE_TRUNC(first_observed_date, WEEK(SUNDAY)) AS cohort_week
    FROM gold.dim_users
),
cohort_sizes AS (
    SELECT cohort_week, COUNT(*) AS cohort_users
    FROM user_cohorts
    GROUP BY cohort_week
),
calendar_weeks AS (
    SELECT DATE_TRUNC(date_key, WEEK(SUNDAY)) AS activity_week,
        COUNT(*) AS observed_calendar_days
    FROM gold.dim_date
    GROUP BY activity_week
),
user_activity AS (
    SELECT DISTINCT user_key,
        DATE_TRUNC(date_key, WEEK(SUNDAY)) AS activity_week
    FROM gold.fact_events
),
activity_counts AS (
    SELECT c.cohort_week, a.activity_week,
        COUNT(*) AS active_users
    FROM user_activity AS a
    JOIN user_cohorts AS c USING (user_key)
    GROUP BY c.cohort_week, a.activity_week
),
cohort_grid AS (
    SELECT c.cohort_week, w.activity_week,
        DATE_DIFF(w.activity_week, c.cohort_week, WEEK(SUNDAY)) AS week_number,
        c.cohort_users,
        w.observed_calendar_days,
        w.observed_calendar_days = 7 AS is_complete_activity_week,
        COALESCE(a.active_users, 0) AS active_users
    FROM cohort_sizes AS c
    CROSS JOIN calendar_weeks AS w
    LEFT JOIN activity_counts AS a
        ON a.cohort_week = c.cohort_week AND a.activity_week = w.activity_week
    WHERE w.activity_week >= c.cohort_week
)
SELECT *,
    IF(is_complete_activity_week,
        SAFE_DIVIDE(active_users, cohort_users), NULL) AS retention_rate
FROM cohort_grid;
