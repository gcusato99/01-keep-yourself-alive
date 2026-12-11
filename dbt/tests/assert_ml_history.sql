SELECT *
FROM {{ ref('ml_session_history') }}

WHERE previous_sessions_30d < 0

   OR previous_purchasing_sessions_30d < 0

   OR previous_purchasing_sessions_30d
       > previous_sessions_30d

   OR previous_transactions_30d < 0

   OR previous_conversion_rate_30d
       NOT BETWEEN 0 AND 1

   OR days_since_previous_session
       NOT BETWEEN 0 AND 30

   OR days_since_previous_purchase
       NOT BETWEEN 0 AND 30

   OR has_previous_session_30d
       IS DISTINCT FROM (previous_sessions_30d > 0)

   OR has_previous_purchase_30d
       IS DISTINCT FROM (previous_transactions_30d > 0)

   OR (days_since_previous_session IS NULL)
       IS DISTINCT FROM (previous_sessions_30d = 0)

   OR (days_since_previous_purchase IS NULL)
       IS DISTINCT FROM (previous_transactions_30d = 0)