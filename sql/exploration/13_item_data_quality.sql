-- Profile purchase item records without repeating event-level revenue.
SELECT COUNT(*) AS total_item_lines,
    COUNT(DISTINCT item.item_id) AS distinct_product_ids,
    COUNTIF(item.item_id IS NULL) AS missing_product_ids,
    COUNTIF(LOWER(TRIM(item.item_id)) IN ('', '(not set)')) AS placeholder_product_ids,
    COUNTIF(item.item_name IS NULL) AS missing_product_names,
    COUNTIF(item.quantity IS NULL) AS missing_quantities,
    COUNTIF(item.quantity <= 0) AS invalid_quantities,
    COUNTIF(item.price_in_usd IS NULL) AS missing_prices,
    COUNTIF(item.price_in_usd < 0) AS negative_prices,
    COUNTIF(item.item_revenue_in_usd IS NULL) AS missing_item_revenue,
    ROUND(SUM(item.item_revenue_in_usd), 2) AS raw_item_revenue_usd
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
CROSS JOIN UNNEST(items) AS item
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase';
