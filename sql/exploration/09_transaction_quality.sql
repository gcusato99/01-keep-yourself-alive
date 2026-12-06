-- Profile purchase events before defining a transaction fact grain.
SELECT COUNT(*) AS purchase_events,
    COUNT(DISTINCT ecommerce.transaction_id) AS distinct_transaction_ids,
    COUNTIF(ecommerce.transaction_id IS NULL) AS missing_transaction_ids,
    COUNTIF(TRIM(ecommerce.transaction_id) = '') AS empty_transaction_ids,
    COUNTIF(ecommerce.purchase_revenue_in_usd IS NULL) AS missing_revenue,
    COUNTIF(ecommerce.purchase_revenue_in_usd < 0) AS negative_revenue,
    COUNTIF(ARRAY_LENGTH(items) = 0) AS purchases_without_items,
    ROUND(SUM(ecommerce.purchase_revenue_in_usd), 2) AS raw_purchase_revenue_usd
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase';
