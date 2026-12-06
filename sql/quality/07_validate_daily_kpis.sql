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
    (SELECT COUNT(DISTINCT user_key) FROM gold.fact_events) AS period_active_users
FROM gold.mart_daily_kpis;
