-- One row per item of a representative usable-ID purchase event.
-- Retain invalid/incomplete lines with flags; exclude from product KPIs as needed.
SELECT
    i.purchase_item_key,
    i.event_key,
    i.transaction_key,
    i.session_key,
    i.user_key,
    i.event_date AS date_key,
    i.item_offset,
    i.product_key,
    i.raw_item_id,
    i.quantity,
    i.price_usd,
    i.item_revenue_usd,
    i.invalid_product_id,
    i.incomplete_commercial_fields
FROM {{ ref('stg_purchase_items') }} AS i
JOIN {{ ref('fact_purchases') }} AS p
    ON i.event_key = p.representative_event_key
    AND i.transaction_key = p.transaction_key
WHERE p.revenue_consistent AND p.commercial_payload_consistent
