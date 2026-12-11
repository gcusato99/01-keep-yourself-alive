SELECT
    -- Identifiers and temporal split
    b.session_key,
    b.user_key,
    b.date_key,
    b.session_start_time,
    b.prediction_time,

    -- Contextual features
    dv.device_type,
    dv.operating_system,
    dv.browser,

    g.country,
    g.region,

    t.acquisition_source,
    t.acquisition_medium,
    t.acquisition_campaign,

    d.weekday_name AS day_of_week,
    CAST(d.is_weekend AS INT64) AS is_weekend,

    EXTRACT(HOUR FROM b.session_start_time)
        AS hour_of_day,

    -- Behavioural features
    b.event_count,
    b.page_view_count,
    b.product_view_count,

    CAST(b.viewed_product AS INT64)
        AS viewed_product,

    CAST(b.added_to_cart AS INT64)
        AS added_to_cart,

    CAST(b.checkout_started AS INT64)
        AS checkout_started,

    CAST(b.used_search AS INT64)
        AS used_search,

    CAST(b.viewed_promotion AS INT64)
        AS viewed_promotion,

    CAST(b.added_shipping_info AS INT64)
        AS added_shipping_info,

    CAST(b.added_payment_info AS INT64)
        AS added_payment_info,

    b.seconds_since_last_event,

    -- Historical features
    h.previous_sessions_30d,
    h.previous_purchasing_sessions_30d,
    h.previous_transactions_30d,
    h.previous_revenue_30d,
    h.previous_conversion_rate_30d,
    h.days_since_previous_session,
    h.days_since_previous_purchase,

    CAST(h.has_previous_session_30d AS INT64)
        AS has_previous_session_30d,

    CAST(h.has_previous_purchase_30d AS INT64)
        AS has_previous_purchase_30d,

    -- Target variable
    b.target_purchase

FROM {{ ref('ml_session_behaviour') }} b

LEFT JOIN {{ ref('ml_session_history') }} h
    USING (session_key)

LEFT JOIN {{ ref('dim_devices') }} dv
    USING (device_key)

LEFT JOIN {{ ref('dim_geography') }} g
    USING (geography_key)

LEFT JOIN {{ ref('dim_traffic_source') }} t
    USING (traffic_source_key)

LEFT JOIN {{ ref('dim_date') }} d
    ON b.date_key = d.date_key