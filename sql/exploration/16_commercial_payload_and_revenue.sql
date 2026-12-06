-- Profile candidate consolidated revenue and commercially meaningful item payloads.
-- Preserve item multiplicity but ignore array order and non-commercial metadata.
WITH purchases AS (
    SELECT transaction_key, session_key, purchase_revenue_usd,
        TO_JSON_STRING(ARRAY(
            SELECT TO_JSON_STRING(STRUCT(
                i.item_id, i.item_variant, i.quantity,
                i.price_in_usd, i.item_revenue_in_usd
            )) AS line_signature
            FROM UNNEST(items) AS i
            ORDER BY line_signature
        )) AS commercial_payload
    FROM silver.stg_purchase_events
),
candidates AS (
    SELECT transaction_key,
        COUNT(*) AS event_count,
        COUNT(DISTINCT session_key) AS session_count,
        COUNT(DISTINCT purchase_revenue_usd) AS revenue_count,
        COUNTIF(purchase_revenue_usd IS NULL) AS missing_revenue_count,
        COUNT(DISTINCT commercial_payload) AS payload_count,
        SUM(purchase_revenue_usd) AS raw_revenue,
        MAX(purchase_revenue_usd) AS candidate_revenue
    FROM purchases
    WHERE transaction_key IS NOT NULL
    GROUP BY transaction_key
)
SELECT COUNT(*) AS candidate_transactions,
    COUNTIF(event_count > 1) AS repeated_groups,
    COUNTIF(session_count > 1 OR revenue_count != 1
        OR missing_revenue_count > 0) AS unsafe_revenue_groups,
    COUNTIF(payload_count > 1) AS commercial_payload_conflicts,
    COUNTIF(event_count > 1 AND payload_count = 1) AS repeated_consistent_payloads,
    ROUND(SUM(raw_revenue), 2) AS raw_usable_id_revenue,
    ROUND(SUM(IF(session_count = 1 AND revenue_count = 1
        AND missing_revenue_count = 0, candidate_revenue, NULL)), 2)
        AS candidate_consolidated_revenue,
    ROUND(SUM(IF(session_count = 1 AND revenue_count = 1
        AND missing_revenue_count = 0, raw_revenue - candidate_revenue, NULL)), 2)
        AS repeated_event_revenue,
    (SELECT ROUND(SUM(purchase_revenue_usd), 2)
     FROM purchases WHERE transaction_key IS NULL) AS unresolved_id_raw_revenue
FROM candidates;
