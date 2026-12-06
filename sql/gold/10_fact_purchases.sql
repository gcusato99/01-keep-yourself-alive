-- One row per usable candidate transaction key.
-- Consolidate revenue only for groups agreeing on session and non-null revenue.
CREATE OR REPLACE VIEW gold.fact_purchases AS
WITH profiled AS (
    SELECT
        *,
        TO_JSON_STRING(ARRAY(
            SELECT TO_JSON_STRING(STRUCT(
                i.item_id, i.item_variant, i.quantity,
                i.price_in_usd, i.item_revenue_in_usd
            )) AS line_signature
            FROM UNNEST(items) AS i
            ORDER BY line_signature
        )) AS commercial_payload
    FROM silver.stg_purchase_events
    WHERE transaction_key IS NOT NULL
),
grouped AS (
    SELECT transaction_key,
        COUNT(*) AS source_purchase_events,
        COUNT(DISTINCT session_key) AS session_count,
        COUNT(DISTINCT purchase_revenue_usd) AS revenue_count,
        COUNTIF(purchase_revenue_usd IS NULL) AS missing_revenue_count,
        COUNT(DISTINCT commercial_payload) AS payload_count,
        SUM(purchase_revenue_usd) AS raw_purchase_revenue_usd,
        MAX(purchase_revenue_usd) AS one_revenue,
        ARRAY_AGG(STRUCT(
            event_key, user_key, session_key, transaction_id,
            event_date, event_time, item_count, reconciliation_status
        ) ORDER BY event_time, event_key LIMIT 1)[OFFSET(0)] AS representative
    FROM profiled
    GROUP BY transaction_key
),
classified AS (
    SELECT *,
        session_count = 1 AND revenue_count = 1
            AND missing_revenue_count = 0 AS revenue_consistent,
        payload_count = 1 AS commercial_payload_consistent
    FROM grouped
)
SELECT transaction_key,
    representative.event_key AS representative_event_key,
    representative.user_key AS user_key,
    representative.session_key AS session_key,
    representative.transaction_id AS transaction_id,
    representative.event_date AS date_key,
    representative.event_time AS purchase_time,
    representative.item_count AS representative_item_count,
    representative.reconciliation_status AS reconciliation_status,
    source_purchase_events,
    revenue_consistent,
    commercial_payload_consistent,
    raw_purchase_revenue_usd,
    IF(revenue_consistent, one_revenue, NULL) AS candidate_revenue_usd,
    IF(revenue_consistent, raw_purchase_revenue_usd - one_revenue, NULL)
        AS repeated_event_revenue_usd
FROM classified;
