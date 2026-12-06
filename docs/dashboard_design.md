# Power BI dashboard design (draft)

M05 serving stage; report has not yet been created. Use Import mode initially, not DirectQuery, to avoid repeatedly scanning the source on every interaction. First connect with the same Google account and select the owner's project and gold dataset. Try the daily KPI mart and date dimension first; validate connection before importing further. Do not enable paid billing just to resolve a connector issue. Microsoft's Google BigQuery connector supports a billing project selection and UseStorageApi option; if access errors occur, inspect the exact error, select the intended project, and consider disabling the Storage API. CSV export of small marts is a fallback if the connector is unavailable. See [Microsoft connector documentation](https://learn.microsoft.com/en-us/power-query/connectors/googlebigquery) and [BigQuery sandbox](https://docs.cloud.google.com/bigquery/docs/sandbox).

## Report pages

1. Executive overview: sessions, any-purchase conversion, candidate transactions, candidate revenue, AOV and historical trends. Distinct active users across date ranges needs a user-date-grain serving view or suitable fact import; do not sum daily active users.
2. Conversion funnel: ordered stage counts, conditional rates, abandonment, device and acquisition breakdown; compare ordered completion with any-purchase conversion.
3. Product performance: revenue, units, top products and category comparisons. Use candidate item revenue, not transaction revenue by product. Transactions containing each product are not additive across products.
4. Acquisition and devices: session counts, conversion, revenue per session, segmented funnel. User acquisition is not session-specific attribution; date is first observed session date.
5. Retention: cohort matrix and pooled return curve, hide incomplete-week rates, retain cohort enrollment sizes. Separate cohort date/age controls from global daily slicer. Do not aggregate retention across week ages.

## Model (planned)

- dim_date -> mart_daily_kpis (one-to-one, single-direction if supported; otherwise use date directly for initial page).
- dim_date -> mart_product_performance and mart_acquisition_performance (one-to-many, single-direction).
- dim_products -> mart_product_performance; dim_devices and dim_traffic_source -> mart_acquisition_performance (one-to-many, single-direction).
- mart_customer_retention is independently filtered by cohort week/age.
- Avoid direct fact-to-fact relationships. Limit device/product/traffic slicers to pages and measures with corresponding dimensions. For a dashboard-level segmented funnel the acquisition mart already supplies the required counts; no need to import the 360,129-row session funnel for that page unless a finer grain is needed.
- Import user-date distinct activity when exact multi-day active users is required; that serving view is not yet implemented. Mark any KPI unavailable under unsupported dimension filters.

## First measures

On mart_daily_kpis, sum sessions, converting_sessions, candidate_transactions and candidate_revenue_usd. Calculate session conversion as DIVIDE(sum converting sessions, sum sessions), candidate AOV as DIVIDE(sum revenue, sum transactions), average observed duration as DIVIDE(sum total_observed_duration_seconds, sum sessions). For daily active users use date-level values only; period distinct users require a distinct count at the user grain.

Initial full-window acceptance: 360,129 sessions; 4,848 converting sessions; 1.3462% conversion; 4,466 candidate transactions; USD 308,830 candidate revenue; USD 69.15 AOV; 203.33s elapsed session duration. All 19 BigQuery views have been validated by the owner; Power BI connection and report measures remain untested.
