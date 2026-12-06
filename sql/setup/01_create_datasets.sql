-- Run with the intended personal GCP project selected.
-- All three datasets must reside in the same US location as the GA4 source.
CREATE SCHEMA IF NOT EXISTS silver
OPTIONS (location = 'US', description = 'Cleaned and validated source data');

CREATE SCHEMA IF NOT EXISTS gold
OPTIONS (location = 'US', description = 'Dimensional data warehouse for product intelligence');

CREATE SCHEMA IF NOT EXISTS quality
OPTIONS (location = 'US', description = 'Data quality validation and reconciliation results');
