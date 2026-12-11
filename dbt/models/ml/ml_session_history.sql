WITH eligible AS (

    SELECT
        session_key,
        user_key,
        session_start_time

    FROM {{ ref('ml_session_behaviour') }}

),

historical_sessions AS (

    SELECT
        e.session_key,

        COUNT(h.session_key) AS previous_sessions_30d,

        COUNTIF(h.has_purchase)
            AS previous_purchasing_sessions_30d,

        MAX(h.session_start_time)
            AS last_previous_session

    FROM eligible e

    LEFT JOIN {{ ref('fact_sessions') }} h
        ON e.user_key = h.user_key

        AND h.session_key != e.session_key

        AND h.session_start_time >= TIMESTAMP_SUB(
            e.session_start_time, INTERVAL 30 DAY
        )

        AND h.session_start_time < e.session_start_time

        AND h.session_end_time < e.session_start_time

    GROUP BY e.session_key

),

historical_purchases AS (

    SELECT
        e.session_key,

        COUNT(DISTINCT p.transaction_key)
            AS previous_transactions_30d,

        SUM(p.candidate_revenue_usd)
            AS previous_revenue_30d,

        MAX(p.purchase_time)
            AS last_previous_purchase

    FROM eligible e

    LEFT JOIN {{ ref('fact_purchases') }} p
        ON e.user_key = p.user_key

        AND p.session_key != e.session_key

        AND p.purchase_time >= TIMESTAMP_SUB(
            e.session_start_time, INTERVAL 30 DAY
        )

        AND p.purchase_time < e.session_start_time

        AND p.revenue_consistent

    LEFT JOIN {{ ref('fact_sessions') }} h
        ON p.session_key = h.session_key

    WHERE p.transaction_key IS NULL
        OR h.session_end_time < e.session_start_time

    GROUP BY e.session_key

)

SELECT
    e.session_key,

    s.previous_sessions_30d,

    s.previous_purchasing_sessions_30d,

    COALESCE(p.previous_transactions_30d, 0)
        AS previous_transactions_30d,

    COALESCE(p.previous_revenue_30d, 0)
        AS previous_revenue_30d,

    COALESCE(
        SAFE_DIVIDE(
            s.previous_purchasing_sessions_30d,
            s.previous_sessions_30d
        ),
        0
    ) AS previous_conversion_rate_30d,

    TIMESTAMP_DIFF(
        e.session_start_time,
        s.last_previous_session,
        SECOND
    ) / 86400.0 AS days_since_previous_session,

    TIMESTAMP_DIFF(
        e.session_start_time,
        p.last_previous_purchase,
        SECOND
    ) / 86400.0 AS days_since_previous_purchase,

    s.previous_sessions_30d > 0
        AS has_previous_session_30d,

    COALESCE(p.previous_transactions_30d, 0) > 0
        AS has_previous_purchase_30d

FROM eligible e

JOIN historical_sessions s USING (session_key)

LEFT JOIN historical_purchases p USING (session_key)