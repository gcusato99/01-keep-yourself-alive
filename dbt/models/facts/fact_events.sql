-- One row per recorded event, with conformed dimension foreign keys.
SELECT
    event_key,
    session_key,
    user_key,
    session_id,
    event_date AS date_key,
    event_time,
    event_name,
    TO_HEX(SHA256(TO_JSON_STRING(
        STRUCT(device_type, operating_system, browser)
    ))) AS device_key,
    TO_HEX(SHA256(TO_JSON_STRING(
        STRUCT(country, region, city)
    ))) AS geography_key,
    TO_HEX(SHA256(TO_JSON_STRING(
        STRUCT(acquisition_source, acquisition_medium, acquisition_campaign)
    ))) AS traffic_source_key,
    1 AS event_count
FROM {{ ref('stg_events') }}
