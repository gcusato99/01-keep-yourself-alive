-- Top ten products by candidate item revenue in the full observation period.
SELECT m.product_key, p.item_name, p.item_category,
    SUM(m.units_sold) AS units_sold,
    SUM(m.transactions_containing_product) AS transactions_containing_product,
    ROUND(SUM(m.candidate_item_revenue_usd), 2) AS candidate_item_revenue_usd
FROM gold.mart_product_performance AS m
JOIN gold.dim_products AS p USING (product_key)
GROUP BY m.product_key, p.item_name, p.item_category
ORDER BY candidate_item_revenue_usd DESC, m.product_key
LIMIT 10;
