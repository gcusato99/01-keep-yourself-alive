-- Grain: one representative purchase date x usable product ID.
-- Only eligible commercial lines; unresolved transaction IDs remain in Silver.
CREATE OR REPLACE VIEW gold.mart_product_performance AS
SELECT
    date_key,
    product_key,
    COUNT(*) AS item_lines,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT transaction_key) AS transactions_containing_product,
    SUM(item_revenue_usd) AS candidate_item_revenue_usd
FROM gold.fact_purchase_items
WHERE NOT invalid_product_id
    AND NOT incomplete_commercial_fields
    AND quantity > 0
    AND price_usd >= 0
    AND item_revenue_usd >= 0
GROUP BY date_key, product_key;
