WITH validation AS (
-- Daily mart acceptance and full-window KPIs.
-- Daily distinct active users are non-additive across dates.
SELECT
    COUNT(*) AS calendar_days,
    COUNT(DISTINCT date_key) AS distinct_dates,
    COUNTIF(date_key IS NULL) AS null_dates,
    SUM(total_events) AS total_events,
    SUM(purchase_events) AS purchase_events,
    SUM(sessions) AS total_sessions,
    SUM(converting_sessions) AS converting_sessions,
    ROUND(100 * SAFE_DIVIDE(SUM(converting_sessions), SUM(sessions)), 4)
        AS session_conversion_pct,
    ROUND(SAFE_DIVIDE(SUM(total_observed_duration_seconds), SUM(sessions)), 2)
        AS avg_observed_duration_seconds,
    SUM(candidate_transactions) AS candidate_transactions,
    ROUND(SUM(candidate_revenue_usd), 2) AS candidate_revenue_usd,
    ROUND(SAFE_DIVIDE(SUM(candidate_revenue_usd), SUM(candidate_transactions)), 2)
        AS candidate_aov_usd,
    SUM(unresolved_id_events) AS unresolved_id_events,
    ROUND(SUM(unresolved_raw_revenue_usd), 2) AS unresolved_raw_revenue_usd,
    (SELECT COUNT(DISTINCT user_key) FROM {{ ref('fact_events') }}) AS period_active_users
FROM {{ ref('mart_daily_kpis') }}
)
SELECT *
FROM validation
WHERE calendar_days IS DISTINCT FROM 92
    OR distinct_dates IS DISTINCT FROM 92
    OR null_dates IS DISTINCT FROM 0
    OR total_events IS DISTINCT FROM 4295584
    OR purchase_events IS DISTINCT FROM 5692
    OR total_sessions IS DISTINCT FROM 360129
    OR converting_sessions IS DISTINCT FROM 4848
    OR session_conversion_pct IS DISTINCT FROM 1.3462
    OR avg_observed_duration_seconds IS DISTINCT FROM 203.33
    OR candidate_transactions IS DISTINCT FROM 4466
    OR candidate_revenue_usd IS DISTINCT FROM 308830
    OR candidate_aov_usd IS DISTINCT FROM 69.15
    OR unresolved_id_events IS DISTINCT FROM 906
    OR unresolved_raw_revenue_usd IS DISTINCT FROM 31817
    OR period_active_users IS DISTINCT FROM 270154
