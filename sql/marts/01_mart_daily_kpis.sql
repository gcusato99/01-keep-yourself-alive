-- Grain: one row per calendar date. Each fact is aggregated before joining.
CREATE OR REPLACE VIEW gold.mart_daily_kpis AS
WITH events AS (
    SELECT date_key,
        COUNT(DISTINCT user_key) AS active_users,
        SUM(event_count) AS total_events,
        COUNTIF(event_name = 'purchase') AS purchase_events
    FROM gold.fact_events
    GROUP BY date_key
),
sessions AS (
    SELECT date_key,
        COUNT(*) AS sessions,
        COUNTIF(has_purchase) AS converting_sessions,
        SUM(observed_duration_seconds) AS total_observed_duration_seconds
    FROM gold.fact_sessions
    GROUP BY date_key
),
purchases AS (
    SELECT date_key,
        COUNTIF(revenue_consistent) AS candidate_transactions,
        SUM(candidate_revenue_usd) AS candidate_revenue_usd
    FROM gold.fact_purchases
    GROUP BY date_key
),
unresolved AS (
    SELECT event_date AS date_key,
        COUNT(*) AS unresolved_id_events,
        SUM(purchase_revenue_usd) AS unresolved_raw_revenue_usd
    FROM silver.stg_purchase_events
    WHERE transaction_key IS NULL
    GROUP BY date_key
),
daily AS (
    SELECT d.date_key,
        COALESCE(e.active_users, 0) AS active_users,
        COALESCE(e.total_events, 0) AS total_events,
        COALESCE(e.purchase_events, 0) AS purchase_events,
        COALESCE(s.sessions, 0) AS sessions,
        COALESCE(s.converting_sessions, 0) AS converting_sessions,
        COALESCE(s.total_observed_duration_seconds, 0) AS total_observed_duration_seconds,
        COALESCE(p.candidate_transactions, 0) AS candidate_transactions,
        COALESCE(p.candidate_revenue_usd, 0) AS candidate_revenue_usd,
        COALESCE(u.unresolved_id_events, 0) AS unresolved_id_events,
        COALESCE(u.unresolved_raw_revenue_usd, 0) AS unresolved_raw_revenue_usd
    FROM gold.dim_date AS d
    LEFT JOIN events AS e USING (date_key)
    LEFT JOIN sessions AS s USING (date_key)
    LEFT JOIN purchases AS p USING (date_key)
    LEFT JOIN unresolved AS u USING (date_key)
)
SELECT *,
    SAFE_DIVIDE(converting_sessions, sessions) AS session_conversion_rate,
    SAFE_DIVIDE(total_observed_duration_seconds, sessions)
        AS avg_observed_duration_seconds,
    SAFE_DIVIDE(candidate_revenue_usd, candidate_transactions)
        AS candidate_aov_usd
FROM daily;
