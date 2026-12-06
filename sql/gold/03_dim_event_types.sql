-- One row per observed event name.
CREATE OR REPLACE VIEW gold.dim_event_types AS
SELECT DISTINCT event_name
FROM silver.stg_events
WHERE event_name IS NOT NULL;
