-- Aggregate each grain independently to avoid revenue fan-out.
WITH purchases AS (
    SELECT COUNT(*) AS purchase_events,
        COUNT(DISTINCT event_key) AS distinct_purchase_event_keys,
        COUNT(DISTINCT transaction_key) AS candidate_transactions,
        COUNTIF(transaction_key IS NULL) AS unresolved_id_events,
        ROUND(SUM(purchase_revenue_usd), 2) AS raw_purchase_revenue_usd,
        COUNTIF(reconciliation_status = 'reconciled') AS reconciled,
        COUNTIF(reconciliation_status = 'unreconciled') AS unreconciled,
        COUNTIF(reconciliation_status = 'incomplete_revenue') AS incomplete_revenue,
        COUNTIF(reconciliation_status = 'no_items') AS no_items
    FROM silver.stg_purchase_events
),
items AS (
    SELECT COUNT(*) AS item_lines,
        COUNT(DISTINCT purchase_item_key) AS distinct_item_keys,
        COUNTIF(invalid_product_id) AS invalid_product_lines,
        COUNTIF(incomplete_commercial_fields) AS incomplete_item_lines,
        ROUND(SUM(item_revenue_usd), 2) AS raw_item_revenue_usd
    FROM silver.stg_purchase_items
)
SELECT * FROM purchases CROSS JOIN items;
