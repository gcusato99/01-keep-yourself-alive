# Warehouse architecture

Status: M03 design draft. The project owner confirms that silver, gold and quality datasets have been created in BigQuery. The project owner confirms deployment and validation of silver.stg_events. Both purchase staging views have been deployed by the owner and passed all 14 initial acceptance checks. Core Gold dimensions have been deployed and validated by the owner; contextual dimensions have also been deployed and validated by the owner. Event and session facts are deployed and validated by the owner. Commercial fact design is in progress.

## Layers

- Source/Bronze: public GA4 historical events (2020-11-01 through 2021-01-31); do not duplicate initially.
- Silver: normalized event-grain staging, purchase-event staging and item observation staging, retaining source lineage.
- Gold: conformed dimensions and facts; use a fact constellation, not a single flattened table.
- Quality: validation results and exceptions.
- Serving: Power BI and later predictive modeling.

All datasets are in US; run scripts with the intended project selected. GitHub stores reproducible DDL and SQL; BigQuery Sandbox has storage and query limits and 60-day object expiration. Initially use logical staging views to avoid unnecessary persistent data copies; view queries still consume query-processing quota. Later evaluate physical tables based on measured query costs and access patterns. Avoid partition expiration on historical event-date partitions; confirm expiry behavior before materializing historical data. Do not rely on unsupported DML in sandbox.

## Fact grains and measures

| Fact | Grain | Primary key | Measures / attributes |
|---|---|---|---|
| fact_events | Observed event | event_key STRING | event_count INT64 (1), event_time TIMESTAMP, event_date DATE, user_key STRING, session_key STRING, event_name STRING, device and geo keys |
| fact_sessions | Observed user-session pair | session_key STRING | event_count INT64, start and end TIMESTAMP, observed duration FLOAT64, purchase-event count INT64, first observed date DATE, user_key STRING, start-event count INT64, quality flags BOOL |
| fact_purchases | Candidate consolidated user-transaction with usable ID | transaction_key STRING | representative purchase date DATE, user_key STRING, session_key STRING, candidate revenue (USD), raw event count INT64, reconciliation and conflict flags BOOL |
| fact_purchase_items | Purchase-event item observation (not deduplicated order line) | purchase_item_key STRING | event_key STRING, array offset INT64, date DATE, user_key STRING, product_key STRING (nullable or unknown), quantity INT64, item revenue and price USD, quality flags BOOL |

Revenue measures retain source FLOAT64 in staging; decide currency precision and NUMERIC conversion rules during implementation. Do not expose raw item observation revenue as deduplicated product sales. A consolidated item fact or separately labeled analytical mart requires explicit payload comparison and representative-record rules. Preserve 906 known unresolved transaction-ID events separately and reconcile with raw totals. Candidate transaction keys are not independently verified orders.

## Conformed dimensions (proposed)

| Dimension | Key | Attributes |
|---|---|---|
| dim_date | date_key DATE | year, quarter, month, day, weekday |
| dim_users | user_key STRING (= user_pseudo_id) | first/last observed dates, first-touch timestamp where reliable |
| dim_devices | device_key STRING | category, operating system, browser |
| dim_geography | geography_key STRING | continent, country, region, city |
| dim_event_types | event_name STRING | event classification |
| dim_traffic_source | traffic_source_key STRING | user-level acquisition source, medium, campaign; do not confuse with session attribution |
| dim_products | product_key STRING | usable item_id, canonical name, brand, category; attribute conflict policy pending |

Session attributes will use the first observed event (deterministic tie-break) where appropriate; user acquisition attributes are not session acquisition. Fact event date uses the original source event_date parsed to DATE; UTC event time is preserved separately. Session date uses the date of the first observed event. Dimensions filter fact tables in one-to-many direction. Do not directly join facts of different grain for reporting; aggregate separately or use tested bridge logic. Unknown or invalid dimension members require an explicit policy.

## Logical ERD

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_EVENTS : filters
    DIM_USERS ||--o{ FACT_EVENTS : identifies
    DIM_DEVICES ||--o{ FACT_EVENTS : describes
    DIM_GEOGRAPHY ||--o{ FACT_EVENTS : locates
    DIM_EVENT_TYPES ||--o{ FACT_EVENTS : classifies
    DIM_TRAFFIC_SOURCE ||--o{ FACT_EVENTS : attributes
    DIM_DATE ||--o{ FACT_SESSIONS : filters
    DIM_USERS ||--o{ FACT_SESSIONS : identifies
    DIM_DEVICES ||--o{ FACT_SESSIONS : describes
    DIM_GEOGRAPHY ||--o{ FACT_SESSIONS : locates
    DIM_TRAFFIC_SOURCE ||--o{ FACT_SESSIONS : attributes
    DIM_DATE ||--o{ FACT_PURCHASES : filters
    DIM_USERS ||--o{ FACT_PURCHASES : identifies
    DIM_DATE ||--o{ FACT_PURCHASE_ITEMS : filters
    DIM_USERS ||--o{ FACT_PURCHASE_ITEMS : identifies
    DIM_PRODUCTS ||--o{ FACT_PURCHASE_ITEMS : describes
```

## Key conventions

- user_key: original pseudonymous user identifier.
- session_key: TO_HEX(SHA256(TO_JSON_STRING(STRUCT(user_key, session_id)))).
- event_key: hash of an ordered named STRUCT with user_key, session_id, event_timestamp_micros and event_name.
- transaction_key: hash of an ordered named STRUCT with user_key and valid original transaction_id.
- purchase_item_key: hash of an ordered named STRUCT with event_key and zero-based item offset.
- Use identical field names, order and data types every time keys are generated. Test uniqueness and referential integrity; never assume a hash proves source key uniqueness.

## Physical design candidates

For physical fact tables, evaluate date partitioning (monthly or daily depending on measured partition sizes) and clustering by common filter keys such as user_key, session_key and event_name. Small tables and dimensions can remain unpartitioned. Logical views cannot be physically partitioned or clustered. Avoid unnecessary copies in the sandbox; measure storage and scan volume before materializing.

## Initial acceptance checks

- Staging has 4,295,584 rows, unique event keys and 360,129 distinct session keys.
- Required keys and parsed dates are non-null, and purchase event count remains 5,692.
- Purchase-event revenue remains USD 362,165 at raw grain.
- Subsequent quality tests reconcile item line counts, flag incomplete and placeholder data, validate referential integrity and keep candidate revenue separate from unresolved-ID revenue.
- Deferred decisions: session_engaged normalization; product canonical attributes; purchase payload equivalence, candidate consolidation and reporting coverage; cross-date schema checks.

## Implementation order

1. Event staging and basic validation.
2. Purchase-event and item observation staging, quality flags and reconciliation.
3. Core dimensions, session and event facts.
4. Candidate purchase consolidation, product dimensions and validated analytical marts.
5. Quality tests, documentation and dashboard.

See [source profiling](source_profiling.md) for empirical evidence supporting this draft.

## Event staging acceptance results

Owner-executed validation matched all six baseline metrics: 4,295,584 events, 4,295,584 distinct event keys, 360,129 distinct session keys, 0 invalid core fields, 5,692 purchase events and USD 362,165 raw purchase revenue. This is structural and aggregate validation, not independent commercial ground truth.

## Purchase staging implementation

Keep all purchase events, including 906 known unresolved transaction IDs. Generate candidate transaction keys only for usable IDs, without consolidating events. Reconcile at purchase-event grain and classify each event as no_items, incomplete_revenue, reconciled or unreconciled (USD 0.01 tolerance). Unnest item arrays with zero-based offsets to preserve original item observations. Flag invalid product IDs and missing commercial attributes; do not impute or deduplicate. Aggregate each grain separately in validation to avoid fan-out. Both views are deployed and validated by the owner.

## Purchase staging acceptance results

Owner-executed validation matched all 14 baseline metrics: 5,692 purchase events and distinct event keys; 4,466 candidate transactions; 906 unresolved-ID events; USD 362,165 raw event revenue; 4,241 reconciled, 1,001 unreconciled, 448 incomplete-revenue and 2 no-item events; 16,003 item observations and distinct item keys; 448 invalid-product lines and 448 incomplete item lines; USD 362,110 raw item revenue. These checks confirm structural and aggregate preservation, not independently verified transactions or deduplicated revenue.

## Core Gold dimensions — implemented

Start with logical views: dim_date (92 calendar days in the fixed observation window, including any days without events), dim_users (one row per observed pseudonymous identifier with first/last observed dates), and dim_event_types (one row per source event name). First-observed date is not necessarily acquisition date; first-touch timestamp is deferred. Date weekday numbering follows BigQuery DAYOFWEEK (Sunday=1). Validate expected row counts, uniqueness and non-null keys. Referential integrity checks will follow when building the facts. Owner-executed checks confirmed 92 dates, 270,154 user IDs and 17 event names, each with matching distinct key counts and zero NULL keys.

## Contextual dimensions — implemented

Generate distinct observed combinations, then hash an ordered named STRUCT with the exact field names and types preserved. Device key fields: device_type, operating_system, browser. Geography key fields: country, region, city (continent deferred because it is not in current staging). Traffic source key fields: acquisition_source, acquisition_medium, acquisition_campaign; these describe user acquisition, not session-specific attribution. Preserve NULL and placeholder attribute values rather than filtering away events; NULL attributes serialize as explicit JSON nulls, giving even an all-NULL combination a non-null deterministic key. Reuse identical expressions when constructing fact foreign keys. These dimensions represent descriptive combinations, not unique physical devices or individual locations. Owner-executed validation confirmed 49 device combinations, 973 geography combinations and 15 acquisition combinations; each has the same number of distinct keys and zero NULL keys. Referential integrity for the event and session facts has passed. Product dimension remains pending attribute-consistency policy.

## Event and session facts — implemented

Both facts are initially logical views. fact_events preserves one event per row and uses the exact contextual dimension hash expressions, the original user and event type keys, and source event date as date_key. fact_sessions groups by session_key, user_key and session_id; the earliest observed event determines date, device, geography and acquisition keys (event_key is a deterministic tie-breaker, not a reconstruction of chronological order within timestamp ties). Observed start/end times are min/max event timestamps, not necessarily actual session boundaries. Sum event_count and purchase_event_count to reconcile with source; has_purchase is a session conversion flag independent of transaction ID usability. Session duration is elapsed time, not active engagement. Missing and repeated start-event flags preserve anomalies. Validate uniqueness and expected row counts (4,295,584 and 360,129), represented event and purchase counts (4,295,584 and 5,692 per fact) and zero orphan rows across applicable dimensions. No claim of enforced database foreign-key constraints. The owner executed and validated both views. Ordered funnel, engagement normalization and purchase consolidation are deferred.

## Event and session fact acceptance results

Owner-executed checks confirmed 4,295,584 event rows and distinct event keys, and 360,129 session rows and distinct session keys. Each fact represents 4,295,584 events and 5,692 purchase events, with zero orphan rows across its applicable dimensions. These are logical integrity checks, not enforced constraints.

## Commercial model — pending profiling

Before publishing consolidated revenue and product-level metrics, compare normalized commercial item payloads (item ID, variant, quantity, USD price and USD revenue), retaining multiplicity and ignoring array order. Quantify candidate revenue once per usable transaction group only when session and non-null revenue agree. Report unresolved-ID raw revenue separately; repeated-event revenue is an analytical adjustment under a provisional consolidation policy, not independently verified duplicate sales. Product description conflicts are profiled at the usable item ID grain; canonical attribute choice remains pending. Draft exploration scripts 16 and 17 await execution.
