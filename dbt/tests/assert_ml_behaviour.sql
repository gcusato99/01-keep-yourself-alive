SELECT *
FROM {{ ref('ml_session_behaviour') }}

WHERE seconds_since_last_event IS NULL
   OR seconds_since_last_event NOT BETWEEN 0 AND 30

   OR event_count <= 0

   OR page_view_count < 0

   OR product_view_count < 0

   OR page_view_count > event_count

   OR product_view_count > event_count

   OR TIMESTAMP_DIFF(
       prediction_time,
       session_start_time,
       MICROSECOND
   ) != 180000000