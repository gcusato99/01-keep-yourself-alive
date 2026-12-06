-- Validate cohort coverage and retention eligibility.
WITH checks AS (
    SELECT COUNT(*) AS cohort_week_rows,
        COUNT(DISTINCT TO_JSON_STRING(STRUCT(cohort_week, activity_week)))
            AS distinct_cohort_week_keys,
        COUNT(DISTINCT cohort_week) AS cohorts,
        SUM(IF(week_number = 0, cohort_users, 0)) AS enrolled_users,
        COUNTIF(week_number = 0 AND active_users != cohort_users)
            AS invalid_enrollment_rows,
        COUNTIF(active_users > cohort_users OR active_users < 0 OR cohort_users <= 0
            OR week_number < 0) AS invalid_population_rows,
        COUNTIF(NOT is_complete_activity_week) AS partial_week_rows,
        COUNTIF(NOT is_complete_activity_week AND retention_rate IS NOT NULL)
            AS invalid_partial_rates,
        COUNTIF(is_complete_activity_week AND
            (retention_rate IS NULL OR retention_rate < 0 OR retention_rate > 1))
            AS invalid_complete_rates
    FROM gold.mart_customer_retention
)
SELECT *,
    (SELECT COUNT(*) FROM gold.dim_users) AS expected_enrolled_users
FROM checks;
