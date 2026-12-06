-- One row per purchase event, including unresolved transaction IDs.
CREATE OR REPLACE VIEW silver.stg_purchase_events AS
WITH profiled AS (
    SELECT
        event_key, session_key, user_key, event_date, event_time,
        transaction_id, purchase_revenue_usd, items,
        CASE
            WHEN transaction_id IS NULL THEN 'missing'
            WHEN LOWER(TRIM(transaction_id)) IN ('', '(not set)') THEN 'placeholder'
            ELSE 'usable'
        END AS transaction_id_status,
        ARRAY_LENGTH(items) AS item_count,
        (SELECT AS STRUCT
            SUM(i.item_revenue_in_usd) AS item_revenue_usd,
            COUNTIF(i.item_revenue_in_usd IS NULL) AS missing_revenue_lines
         FROM UNNEST(items) AS i) AS item_profile
    FROM silver.stg_events
    WHERE event_name = 'purchase'
)
SELECT
    * EXCEPT(item_profile),
    IF(transaction_id_status = 'usable',
        TO_HEX(SHA256(TO_JSON_STRING(STRUCT(user_key, transaction_id)))),
        NULL) AS transaction_key,
    item_profile.item_revenue_usd AS item_revenue_usd,
    item_profile.missing_revenue_lines AS missing_revenue_lines,
    purchase_revenue_usd - item_profile.item_revenue_usd AS revenue_difference_usd,
    CASE
        WHEN item_count = 0 THEN 'no_items'
        WHEN purchase_revenue_usd IS NULL OR item_profile.missing_revenue_lines > 0
            THEN 'incomplete_revenue'
        WHEN ABS(purchase_revenue_usd - item_profile.item_revenue_usd) <= 0.01
            THEN 'reconciled'
        ELSE 'unreconciled'
    END AS reconciliation_status
FROM profiled;
