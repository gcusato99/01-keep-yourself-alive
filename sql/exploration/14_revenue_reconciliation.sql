-- Reconcile purchase and item revenue at original event grain.
WITH purchases AS (
    SELECT
        ecommerce.purchase_revenue_in_usd AS purchase_revenue,
        ARRAY_LENGTH(items) AS item_count,
        (
            SELECT AS STRUCT
                SUM(item.item_revenue_in_usd) AS item_revenue,
                COUNTIF(item.item_revenue_in_usd IS NULL) AS missing_revenue_lines,
                COUNTIF(
                    LOWER(TRIM(item.item_id)) IN ('', '(not set)')
                    AND item.quantity IS NULL
                    AND item.price_in_usd IS NULL
                    AND item.item_revenue_in_usd IS NULL
                ) AS incomplete_placeholder_lines
            FROM UNNEST(items) AS item
        ) AS item_profile
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND event_name = 'purchase'
),
reconciliation AS (
    SELECT *, purchase_revenue - item_profile.item_revenue AS revenue_difference
    FROM purchases
)
SELECT COUNT(*) AS purchase_events,
    COUNTIF(item_count = 0) AS purchases_without_items,
    COUNTIF(item_profile.missing_revenue_lines > 0) AS purchases_with_missing_item_revenue,
    SUM(item_profile.incomplete_placeholder_lines) AS incomplete_placeholder_lines,
    COUNTIF(item_count > 0 AND item_profile.missing_revenue_lines = 0
        AND ABS(revenue_difference) <= 0.01) AS reconciled_purchases,
    COUNTIF(item_count > 0 AND item_profile.missing_revenue_lines = 0
        AND ABS(revenue_difference) > 0.01) AS unreconciled_purchases,
    ROUND(SUM(ABS(revenue_difference)), 2) AS total_absolute_difference_usd,
    ROUND(MAX(ABS(revenue_difference)), 2) AS max_difference_usd
FROM reconciliation;
