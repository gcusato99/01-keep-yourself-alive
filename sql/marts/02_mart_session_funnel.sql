-- Grain: one row per observed session, including sessions with no funnel events.
-- Select the earliest eligible event after each previous stage; timestamps must increase.
CREATE OR REPLACE VIEW gold.mart_session_funnel AS
WITH relevant_events AS (
    SELECT
        session_key,
        ARRAY_AGG(STRUCT(event_name, event_time)) AS funnel_events
    FROM gold.fact_events
    WHERE event_name IN ('view_item', 'add_to_cart', 'begin_checkout', 'purchase')
    GROUP BY session_key
),
base AS (
    SELECT
        s.session_key,
        s.user_key,
        s.date_key,
        s.device_key,
        s.geography_key,
        s.traffic_source_key,
        s.has_purchase,
        COALESCE(r.funnel_events, ARRAY<STRUCT<event_name STRING, event_time TIMESTAMP>>[])
            AS funnel_events
    FROM gold.fact_sessions AS s
    LEFT JOIN relevant_events AS r USING (session_key)
),
view_stage AS (
    SELECT *,
        (SELECT MIN(e.event_time) FROM UNNEST(funnel_events) AS e
         WHERE e.event_name = 'view_item') AS product_view_time
    FROM base
),
cart_stage AS (
    SELECT *,
        (SELECT MIN(e.event_time) FROM UNNEST(funnel_events) AS e
         WHERE e.event_name = 'add_to_cart'
           AND e.event_time > product_view_time) AS add_to_cart_time
    FROM view_stage
),
checkout_stage AS (
    SELECT *,
        (SELECT MIN(e.event_time) FROM UNNEST(funnel_events) AS e
         WHERE e.event_name = 'begin_checkout'
           AND e.event_time > add_to_cart_time) AS checkout_time
    FROM cart_stage
),
purchase_stage AS (
    SELECT *,
        (SELECT MIN(e.event_time) FROM UNNEST(funnel_events) AS e
         WHERE e.event_name = 'purchase'
           AND e.event_time > checkout_time) AS ordered_purchase_time
    FROM checkout_stage
)
SELECT
    * EXCEPT(funnel_events),
    product_view_time IS NOT NULL AS reached_product_view,
    add_to_cart_time IS NOT NULL AS reached_cart,
    checkout_time IS NOT NULL AS reached_checkout,
    ordered_purchase_time IS NOT NULL AS completed_funnel,
    CASE
        WHEN ordered_purchase_time IS NOT NULL THEN 4
        WHEN checkout_time IS NOT NULL THEN 3
        WHEN add_to_cart_time IS NOT NULL THEN 2
        WHEN product_view_time IS NOT NULL THEN 1
        ELSE 0
    END AS furthest_stage
FROM purchase_stage;
