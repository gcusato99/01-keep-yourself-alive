WITH sessions AS (

    SELECT
        session_key,
        user_key,
        date_key,
        session_start_time,
        device_key,
        geography_key,
        traffic_source_key,

        TIMESTAMP_ADD(
            session_start_time, INTERVAL 180 SECOND
        ) AS prediction_time

    FROM {{ ref('fact_sessions') }}

),

behaviour AS (

    SELECT
        s.session_key,

        COUNTIF(
            e.event_time BETWEEN
                TIMESTAMP_SUB(s.prediction_time, INTERVAL 30 SECOND)
                AND s.prediction_time
        ) > 0 AS recently_active,

        COUNTIF(
            e.event_name = 'purchase'
            AND e.event_time <= s.prediction_time
        ) > 0 AS already_purchased,

        COUNTIF(
            e.event_time <= s.prediction_time
        ) AS event_count,

        COUNTIF(
            e.event_name = 'page_view'
            AND e.event_time <= s.prediction_time
        ) AS page_view_count,

        COUNTIF(
            e.event_name = 'view_item'
            AND e.event_time <= s.prediction_time
        ) AS product_view_count,

        COUNTIF(
            e.event_name = 'view_item'
            AND e.event_time <= s.prediction_time
        ) > 0 AS viewed_product,

        COUNTIF(
            e.event_name = 'add_to_cart'
            AND e.event_time <= s.prediction_time
        ) > 0 AS added_to_cart,

        COUNTIF(
            e.event_name = 'begin_checkout'
            AND e.event_time <= s.prediction_time
        ) > 0 AS checkout_started,

        COUNTIF(
            e.event_name = 'view_search_results'
            AND e.event_time <= s.prediction_time
        ) > 0 AS used_search,

        COUNTIF(
            e.event_name = 'view_promotion'
            AND e.event_time <= s.prediction_time
        ) > 0 AS viewed_promotion,

        COUNTIF(
            e.event_name = 'add_shipping_info'
            AND e.event_time <= s.prediction_time
        ) > 0 AS added_shipping_info,

        COUNTIF(
            e.event_name = 'add_payment_info'
            AND e.event_time <= s.prediction_time
        ) > 0 AS added_payment_info,

        TIMESTAMP_DIFF(
            s.prediction_time,
            MAX(IF(
                e.event_time <= s.prediction_time,
                e.event_time,
                NULL
            )),
            MICROSECOND
        ) / 1000000.0 AS seconds_since_last_event,

        COUNTIF(
            e.event_name = 'purchase'
            AND e.event_time > s.prediction_time
            AND e.event_time <= TIMESTAMP_ADD(
                s.prediction_time, INTERVAL 24 HOUR
            )
        ) > 0 AS subsequent_purchase

    FROM sessions s

    JOIN {{ ref('fact_events') }} e
        USING (session_key)

    GROUP BY
        s.session_key,
        s.prediction_time

)

SELECT
    s.*,

    b.event_count,
    b.page_view_count,
    b.product_view_count,
    b.viewed_product,
    b.added_to_cart,
    b.checkout_started,
    b.used_search,
    b.viewed_promotion,
    b.added_shipping_info,
    b.added_payment_info,
    b.seconds_since_last_event,

    CAST(b.subsequent_purchase AS INT64) AS target_purchase

FROM sessions s

JOIN behaviour b USING (session_key)

WHERE b.recently_active
    AND NOT b.already_purchased
    AND s.date_key BETWEEN DATE '2020-12-01'
                       AND DATE '2021-01-30'
    AND s.prediction_time >= TIMESTAMP '2020-12-01 00:00:00+00'
    AND TIMESTAMP_ADD(s.prediction_time, INTERVAL 24 HOUR)
        < TIMESTAMP '2021-02-01 00:00:00+00'