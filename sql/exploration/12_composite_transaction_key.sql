-- Evaluate candidate transaction grain after excluding known unusable IDs.
WITH purchases AS (
    SELECT user_pseudo_id, ecommerce.transaction_id AS transaction_id,
        ecommerce.purchase_revenue_in_usd AS revenue,
        TO_JSON_STRING(items) AS item_payload,
        (SELECT MAX(ep.value.int_value)
         FROM UNNEST(event_params) AS ep
         WHERE ep.key = 'ga_session_id') AS session_id
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND event_name = 'purchase'
        AND ecommerce.transaction_id IS NOT NULL
        AND LOWER(TRIM(ecommerce.transaction_id)) NOT IN ('', '(not set)')
),
transactions AS (
    SELECT user_pseudo_id, transaction_id,
        COUNT(*) AS event_count,
        COUNT(DISTINCT session_id) AS distinct_sessions,
        COUNT(DISTINCT revenue) AS distinct_revenues,
        COUNT(DISTINCT item_payload) AS distinct_payloads,
        SUM(revenue) AS raw_revenue
    FROM purchases
    GROUP BY user_pseudo_id, transaction_id
)
SELECT COUNT(*) AS candidate_transactions,
    SUM(event_count) AS total_purchase_events,
    COUNTIF(event_count > 1) AS repeated_transactions,
    COUNTIF(distinct_sessions > 1) AS session_conflicts,
    COUNTIF(distinct_revenues > 1) AS revenue_conflicts,
    COUNTIF(distinct_payloads > 1) AS item_payload_conflicts,
    ROUND(SUM(raw_revenue), 2) AS raw_revenue_usd
FROM transactions;
