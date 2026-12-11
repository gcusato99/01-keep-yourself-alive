WITH validation AS (
-- Validate the ordered funnel and calculate full-window stage conversion rates.
WITH counts AS (
    SELECT
        COUNT(*) AS total_sessions,
        COUNT(DISTINCT session_key) AS distinct_session_keys,
        COUNTIF(session_key IS NULL) AS null_session_keys,
        COUNTIF(reached_product_view) AS product_view_sessions,
        COUNTIF(reached_cart) AS cart_sessions,
        COUNTIF(reached_checkout) AS checkout_sessions,
        COUNTIF(completed_funnel) AS ordered_purchase_sessions,
        COUNTIF(has_purchase) AS any_purchase_sessions,
        COUNTIF(has_purchase AND NOT completed_funnel)
            AS purchases_outside_ordered_funnel,
        COUNTIF(
            (reached_cart AND (NOT reached_product_view
                OR add_to_cart_time <= product_view_time))
            OR (reached_checkout AND (NOT reached_cart
                OR checkout_time <= add_to_cart_time))
            OR (completed_funnel AND (NOT reached_checkout
                OR ordered_purchase_time <= checkout_time
                OR NOT has_purchase))
        ) AS invalid_sequences
    FROM {{ ref('mart_session_funnel') }}
)
SELECT *,
    ROUND(100 * SAFE_DIVIDE(product_view_sessions, total_sessions), 4)
        AS session_to_view_pct,
    ROUND(100 * SAFE_DIVIDE(cart_sessions, product_view_sessions), 4)
        AS view_to_cart_pct,
    ROUND(100 * SAFE_DIVIDE(checkout_sessions, cart_sessions), 4)
        AS cart_to_checkout_pct,
    ROUND(100 * SAFE_DIVIDE(ordered_purchase_sessions, checkout_sessions), 4)
        AS checkout_to_purchase_pct,
    ROUND(100 * SAFE_DIVIDE(ordered_purchase_sessions, total_sessions), 4)
        AS ordered_conversion_pct,
    ROUND(100 * SAFE_DIVIDE(any_purchase_sessions, total_sessions), 4)
        AS overall_conversion_pct
FROM counts
)
SELECT *
FROM validation
WHERE total_sessions IS DISTINCT FROM 360129
    OR distinct_session_keys IS DISTINCT FROM 360129
    OR null_session_keys IS DISTINCT FROM 0
    OR product_view_sessions IS DISTINCT FROM 77020
    OR cart_sessions IS DISTINCT FROM 14380
    OR checkout_sessions IS DISTINCT FROM 5187
    OR ordered_purchase_sessions IS DISTINCT FROM 2778
    OR any_purchase_sessions IS DISTINCT FROM 4848
    OR purchases_outside_ordered_funnel IS DISTINCT FROM 2070
    OR invalid_sequences IS DISTINCT FROM 0
