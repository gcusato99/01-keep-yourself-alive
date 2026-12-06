-- Inspect the 30 most frequently repeated non-null transaction IDs.
WITH purchases AS (
    SELECT
        ecommerce.transaction_id AS transaction_id,
        user_pseudo_id,
        event_timestamp,
        ecommerce.purchase_revenue_in_usd AS revenue,
        TO_JSON_STRING(items) AS item_payload,
        (
            SELECT MAX(ep.value.int_value)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_id
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND event_name = 'purchase'
        AND ecommerce.transaction_id IS NOT NULL
)
SELECT
    transaction_id,
    COUNT(*) AS purchase_events,
    COUNT(DISTINCT user_pseudo_id) AS distinct_users,
    COUNT(DISTINCT TO_JSON_STRING(STRUCT(user_pseudo_id, session_id))) AS distinct_sessions,
    COUNT(DISTINCT revenue) AS distinct_revenue_values,
    COUNT(DISTINCT item_payload) AS distinct_item_payloads,
    COUNT(DISTINCT event_timestamp) AS distinct_timestamps,
    MIN(revenue) AS min_revenue,
    MAX(revenue) AS max_revenue
FROM purchases
GROUP BY transaction_id
HAVING COUNT(*) > 1
ORDER BY purchase_events DESC
LIMIT 30;
