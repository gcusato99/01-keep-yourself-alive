-- Validate event staging against M02 observed counts.
SELECT
    COUNT(*) AS total_events,
    COUNT(DISTINCT event_key) AS distinct_event_keys,
    COUNT(DISTINCT session_key) AS distinct_sessions,
    COUNTIF(user_key IS NULL OR session_id IS NULL
        OR event_timestamp_micros IS NULL OR event_name IS NULL
        OR event_date IS NULL) AS invalid_core_fields,
    COUNTIF(event_name = 'purchase') AS purchase_events,
    ROUND(SUM(IF(event_name = 'purchase', purchase_revenue_usd, 0)), 2)
        AS raw_purchase_revenue_usd
FROM silver.stg_events;
