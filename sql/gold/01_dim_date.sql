-- One row per calendar day in the historical observation window.
CREATE OR REPLACE VIEW gold.dim_date AS
SELECT
    day AS date_key,
    EXTRACT(YEAR FROM day) AS calendar_year,
    EXTRACT(QUARTER FROM day) AS calendar_quarter,
    EXTRACT(MONTH FROM day) AS month_number,
    FORMAT_DATE('%B', day) AS month_name,
    FORMAT_DATE('%Y-%m', day) AS year_month,
    EXTRACT(DAY FROM day) AS day_of_month,
    EXTRACT(DAYOFWEEK FROM day) AS day_of_week,
    FORMAT_DATE('%A', day) AS weekday_name,
    EXTRACT(DAYOFWEEK FROM day) IN (1, 7) AS is_weekend
FROM UNNEST(GENERATE_DATE_ARRAY(DATE '2020-11-01', DATE '2021-01-31')) AS day;
