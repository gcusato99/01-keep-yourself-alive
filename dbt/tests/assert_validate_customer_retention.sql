WITH validation AS (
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
    FROM {{ ref('mart_customer_retention') }}
)
SELECT *,
    (SELECT COUNT(*) FROM {{ ref('dim_users') }}) AS expected_enrolled_users
FROM checks
)
SELECT *
FROM validation
WHERE cohort_week_rows IS DISTINCT FROM 105
    OR distinct_cohort_week_keys IS DISTINCT FROM 105
    OR cohorts IS DISTINCT FROM 14
    OR enrolled_users IS DISTINCT FROM 270154
    OR expected_enrolled_users IS DISTINCT FROM 270154
    OR partial_week_rows IS DISTINCT FROM 14
    OR invalid_enrollment_rows IS DISTINCT FROM 0
    OR invalid_population_rows IS DISTINCT FROM 0
    OR invalid_partial_rates IS DISTINCT FROM 0
    OR invalid_complete_rates IS DISTINCT FROM 0
