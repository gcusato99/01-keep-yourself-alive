-- One row per original purchase-event item array element.
CREATE OR REPLACE VIEW silver.stg_purchase_items AS
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(p.event_key AS event_key, item_offset))))
        AS purchase_item_key,
    p.event_key, p.session_key, p.user_key, p.event_date, p.transaction_key,
    item_offset,
    i.item_id AS raw_item_id,
    CASE
        WHEN i.item_id IS NULL OR LOWER(TRIM(i.item_id)) IN ('', '(not set)')
            THEN NULL
        ELSE i.item_id
    END AS product_key,
    i.item_name, i.item_brand, i.item_category,
    i.quantity, i.price_in_usd AS price_usd,
    i.item_revenue_in_usd AS item_revenue_usd,
    (i.item_id IS NULL OR LOWER(TRIM(i.item_id)) IN ('', '(not set)'))
        AS invalid_product_id,
    (i.quantity IS NULL OR i.price_in_usd IS NULL OR i.item_revenue_in_usd IS NULL)
        AS incomplete_commercial_fields
FROM silver.stg_purchase_events AS p
CROSS JOIN UNNEST(p.items) AS i WITH OFFSET AS item_offset;
