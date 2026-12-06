-- Calendar-week retention, pooled across cohorts with complete observation at each age.
-- Different week numbers can have different eligible cohort populations.
SELECT week_number,
    COUNT(*) AS eligible_cohorts,
    SUM(cohort_users) AS eligible_users,
    SUM(active_users) AS active_users,
    ROUND(100 * SAFE_DIVIDE(SUM(active_users), SUM(cohort_users)), 4)
        AS retention_pct
FROM gold.mart_customer_retention
WHERE is_complete_activity_week
GROUP BY week_number
ORDER BY week_number;
