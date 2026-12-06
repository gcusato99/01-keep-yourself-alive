-- Draft: run in BigQuery with the intended personal project selected.
-- Preserve one row per source event; no deduplication or revenue adjustments.
CREATE OR REPLACE VIEW silver.stg_events AS
WITH extracted AS (
    SELECT
        _TABLE_SUFFIX AS source_table_suffix,
        event_date AS source_event_date,
        SAFE.PARSE_DATE('%Y%m%d', event_date) AS event_date,
        event_timestamp AS event_timestamp_micros,
        TIMESTAMP_MICROS(event_timestamp) AS event_time,
        user_pseudo_id AS user_key,
        (
            SELECT MAX(ep.value.int_value)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_id,
        event_name,
        device.category AS device_type,
        device.operating_system AS operating_system,
        device.web_info.browser AS browser,
        geo.country AS country,
        geo.region AS region,
        geo.city AS city,
        traffic_source.source AS acquisition_source,
        traffic_source.medium AS acquisition_medium,
        traffic_source.name AS acquisition_campaign,
        ecommerce.transaction_id AS transaction_id,
        ecommerce.purchase_revenue_in_usd AS purchase_revenue_usd,
        event_params,
        items
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(user_key, session_id,
        event_timestamp_micros, event_name)))) AS event_key,
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(user_key, session_id)))) AS session_key,
    *
FROM extracted;
