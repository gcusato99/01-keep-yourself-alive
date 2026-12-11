# Warehouse architecture

Status: M03 design draft. The project owner confirms that silver, gold and quality datasets have been created in BigQuery. The project owner confirms deployment and validation of silver.stg_events. Both purchase staging views have been deployed by the owner and passed all 14 initial acceptance checks. Core Gold dimensions have been deployed and validated by the owner; contextual dimensions have also been deployed and validated by the owner. Event and session facts are deployed and validated by the owner. Commercial Gold views are deployed and validated by the owner. Initial warehouse implementation is complete; daily KPI mart is deployed and validated by the owner.

## Layers

- Source/Bronze: public GA4 historical events (2020-11-01 through 2021-01-31); do not duplicate initially.
- Silver: normalized event-grain staging, purchase-event staging and item observation staging, retaining source lineage.
- Gold: conformed dimensions and facts; use a fact constellation, not a single flattened table.
- Quality: validation results and exceptions.
- Serving: Power BI and introductory predictive analytics in Colab.

All datasets are in US; run scripts with the intended project selected. GitHub stores reproducible DDL and SQL; BigQuery Sandbox has storage and query limits and 60-day object expiration. Initially use logical staging views to avoid unnecessary persistent data copies; view queries still consume query-processing quota. Later evaluate physical tables based on measured query costs and access patterns. Avoid partition expiration on historical event-date partitions; confirm expiry behavior before materializing historical data. Do not rely on unsupported DML in sandbox.

## Fact grains and measures

| Fact | Grain | Primary key | Measures / attributes |
|---|---|---|---|
| fact_events | Observed event | event_key STRING | event_count INT64 (1), event_time TIMESTAMP, event_date DATE, user_key STRING, session_key STRING, event_name STRING, device and geo keys |
| fact_sessions | Observed user-session pair | session_key STRING | event_count INT64, start and end TIMESTAMP, observed duration FLOAT64, purchase-event count INT64, first observed date DATE, user_key STRING, start-event count INT64, quality flags BOOL |
| fact_purchases | Candidate consolidated user-transaction with usable ID | transaction_key STRING | representative purchase date DATE, user_key STRING, session_key STRING, candidate revenue (USD), raw event count INT64, reconciliation and conflict flags BOOL |
| fact_purchase_items | Item array element of representative commercially consistent candidate purchase event | purchase_item_key STRING | event_key STRING, array offset INT64, date DATE, user_key STRING, product_key STRING (nullable or unknown), quantity INT64, item revenue and price USD, quality flags BOOL |

Revenue measures retain source FLOAT64 in staging; decide currency precision and NUMERIC conversion rules during implementation. Raw item observations remain in Silver. Gold item facts retain one representative event's item lines per commercially consistent candidate transaction; invalid/incomplete lines are flagged and excluded from product KPIs requiring usable attributes. Preserve 906 known unresolved transaction-ID events separately and reconcile with raw totals. Candidate transaction keys are not independently verified orders.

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

Generate distinct observed combinations, then hash an ordered named STRUCT with the exact field names and types preserved. Device key fields: device_type, operating_system, browser. Geography key fields: country, region, city (continent deferred because it is not in current staging). Traffic source key fields: acquisition_source, acquisition_medium, acquisition_campaign; these describe user acquisition, not session-specific attribution. Preserve NULL and placeholder attribute values rather than filtering away events; NULL attributes serialize as explicit JSON nulls, giving even an all-NULL combination a non-null deterministic key. Reuse identical expressions when constructing fact foreign keys. These dimensions represent descriptive combinations, not unique physical devices or individual locations. Owner-executed validation confirmed 49 device combinations, 973 geography combinations and 15 acquisition combinations; each has the same number of distinct keys and zero NULL keys. Referential integrity for the event and session facts has passed. Product attribute-consistency policy is documented below.

## Event and session facts — implemented

Both facts are initially logical views. fact_events preserves one event per row and uses the exact contextual dimension hash expressions, the original user and event type keys, and source event date as date_key. fact_sessions groups by session_key, user_key and session_id; the earliest observed event determines date, device, geography and acquisition keys (event_key is a deterministic tie-breaker, not a reconstruction of chronological order within timestamp ties). Observed start/end times are min/max event timestamps, not necessarily actual session boundaries. Sum event_count and purchase_event_count to reconcile with source; has_purchase is a session conversion flag independent of transaction ID usability. Session duration is elapsed time, not active engagement. Missing and repeated start-event flags preserve anomalies. Validate uniqueness and expected row counts (4,295,584 and 360,129), represented event and purchase counts (4,295,584 and 5,692 per fact) and zero orphan rows across applicable dimensions. No claim of enforced database foreign-key constraints. The owner executed and validated both views. Ordered funnel, engagement normalization and purchase consolidation are deferred.

## Event and session fact acceptance results

Owner-executed checks confirmed 4,295,584 event rows and distinct event keys, and 360,129 session rows and distinct session keys. Each fact represents 4,295,584 events and 5,692 purchase events, with zero orphan rows across its applicable dimensions. These are logical integrity checks, not enforced constraints.

## Commercial model — profiling results and policy

Before publishing consolidated revenue and product-level metrics, compare normalized commercial item payloads (item ID, variant, quantity, USD price and USD revenue), retaining multiplicity and ignoring array order. Quantify candidate revenue once per usable transaction group only when session and non-null revenue agree. Report unresolved-ID raw revenue separately; repeated-event revenue is an analytical adjustment under a provisional consolidation policy, not independently verified duplicate sales. Owner-executed exercises 16 and 17 found 4,466 candidate transactions, 314 repeated groups, zero unsafe revenue groups, zero normalized commercial payload conflicts and 314 repeated groups with consistent payloads. Raw usable-ID revenue USD 330,348; candidate consolidated USD 308,830; repeated-event USD 21,518; unresolved-ID raw USD 31,817. Product profiling found 809 usable IDs, 15,555 valid-ID item observations, 154 attribute-conflict IDs, one name-conflict ID, zero incomplete name lines and at most three observed attribute combinations.

## Commercial Gold implementation

Product dimension: prefer a complete observed name/brand/category combination when present (non-null, nonblank, non-placeholder), then highest frequency, then lexicographic serialized combination as tie-breaker. If no complete combination exists, choose the most frequent remaining combination. Frequency is based on all purchase observations, so repeated events may influence the choice; this is a descriptive heuristic, not authoritative master data. Preserve conflict count and flag. Products observed only in browsing events are not included.

Purchase fact: group usable transaction keys, require agreement on non-null revenue and one session before publishing candidate revenue; otherwise keep the group flagged with NULL consolidated revenue. Select earliest event timestamp, then event_key, as representative; classify commercial payload consistency separately. Item fact selects only the representative event of groups consistent on both measures, retaining all array elements and quality flags. Invalid products remain NULL and are intentional missing relationships, not unexplained orphan keys. Exclude invalid/incomplete item lines from product KPIs requiring those fields. Unresolved IDs remain in Silver, not counted as verified orders. The consolidated item fact replaces the original Gold raw-observation grain proposal; raw observations remain in Silver. USD revenue remains FLOAT64 in this initial model; display to cents and reconcile using the documented tolerance. There is no independent order-level truth.

Acceptance: 809 unique products, 154 attribute-conflict IDs, 4,466 unique candidate transactions, 4,786 represented usable-ID purchase events, zero unsafe groups and commercial payload conflicts, USD 308,830 candidate revenue plus USD 21,518 repeated-event revenue plus USD 31,817 unresolved raw revenue = USD 362,165. Item rows must match summed representative item counts, with unique item keys and zero unexplained orphans. Reconcile separately at item and purchase grains. The owner has executed and validated all three commercial views.

## Commercial acceptance results

Owner-executed checks: 809 product rows and keys, no NULL product keys, 154 attribute-conflict IDs; 4,466 transaction rows and keys, 4,786 represented usable-ID purchase events, zero unsafe revenue or payload-conflict groups; USD 308,830 candidate revenue, USD 21,518 repeated-event revenue; 13,274 expected and actual representative item rows and distinct item keys, zero invalid-product or incomplete item lines, USD 308,751 selected item revenue; zero purchase and item orphan rows; 906 unresolved-ID events and USD 31,817 unresolved raw revenue. The revenue bridge reconstructs USD 362,165. The candidate transaction/item aggregate difference is USD 79, not proof of per-transaction reconciliation. The original source is obfuscated and candidate consolidated revenue is not independently verified sales. Initial M04 warehouse consists of 14 validated logical views (3 Silver, 7 dimensions, 4 facts).

## M05 — Daily KPI mart implemented

One row per calendar date (92 days). Independently aggregate each fact to date before joining the calendar, avoiding fact-to-fact fan-out. Event counts and daily distinct active users use source event date; sessions and converting sessions use the first observed event date; candidate transaction count and revenue use representative purchase date; unresolved raw revenue uses original purchase event date. Thus cross-midnight sessions and purchases can be attributed to different dates. Daily active users are non-additive across dates; calculate distinct users over the selected period from fact_events. Ratios and average duration must be recomputed from additive numerators/denominators over the selected period, not averaged across dates. Session conversion is any purchase event within the observed session, including unresolved-ID events; candidate AOV is revenue divided by revenue-consistent candidate transactions only. Do not equate conversion with candidate transaction count. The owner executed the daily mart and its acceptance query; all established baseline checks passed. Funnel, cohort retention, product reporting and Power BI follow.

## Daily KPI mart acceptance results

Owner-executed validation: 92 calendar rows and distinct dates, zero NULL dates; 4,295,584 events, 5,692 purchase events, 360,129 sessions, 4,848 converting sessions, 1.3462% session conversion, 203.33 seconds average observed duration, 4,466 candidate transactions, USD 308,830 candidate revenue, USD 69.15 candidate AOV, 906 unresolved-ID events and USD 31,817 unresolved raw revenue. Full-window active user count is 270,154, calculated directly from fact_events rather than summing daily users. Baseline checks matched; converting-session count and rate establish new baseline values. Fifteen logical views are now validated (3 Silver, 7 Gold dimensions, 4 Gold facts, 1 Gold mart). At this checkpoint, no dashboard, ordered funnel, cohort mart, predictive model or automated test runner had been implemented.

## M05 — Ordered session funnel implemented

One row per observed session, including sessions with no funnel events. Session context/date comes from fact_sessions (first observed event); relevant event timestamps come from fact_events. Use a closed, strictly time-ordered sequence: view_item, add_to_cart, begin_checkout, purchase. For each stage select the earliest timestamp strictly after the previous eligible stage, allowing intervening events and repeated attempts. Timestamp ties do not establish sequence, and the arbitrary event_key tie-breaker is not used as chronology. Scope is the same observed session and the available sample only; this does not prove that the same product was viewed, carted and purchased. Retain all sessions and the independent any-purchase flag. Report conditional stage rates and overall ordered completion separately from ordinary session conversion (any purchase, including unresolved transaction IDs). The stage counts must be nonincreasing, ordered purchases cannot exceed any-purchase sessions, and invalid sequences must be zero. Expected total and distinct sessions 360,129; null keys zero; any-purchase sessions 4,848; overall conversion 1.3462%. Ordered stage counts are documented below. Unordered or skipped-stage purchases are not necessarily tracking errors; partial observation, timestamp ties and alternative journeys may explain differences. The owner executed and validated the mart and acceptance script.

## Ordered session funnel acceptance results

Owner-executed results: 360,129 rows and distinct session keys, zero NULL keys and invalid sequences. 77,020 product-view sessions (21.3868% of sessions); 14,380 ordered cart sessions (18.6705% of viewing sessions); 5,187 ordered checkout sessions (36.0709% of cart sessions); 2,778 ordered purchase sessions (53.557% of checkout sessions, 0.7714% of all sessions). Any-purchase sessions 4,848 (1.3462%), of which 2,070 fall outside the strict ordered sequence. The largest proportional stage loss is view-to-cart (81.3295%); the largest absolute loss is session-to-view (283,109 sessions). These are descriptive patterns, not causal explanations. Sixteen warehouse/mart views are validated.

## M05 — Weekly retention mart implemented

Assign each pseudonymous user to the Sunday-start calendar week of their first observed event date, not necessarily actual acquisition. Deduplicate user activity by user and calendar week. Build a cohort-by-activity-week grid including zero-activity cells for weeks on or after enrollment, excluding future weeks. Week 0 is enrollment and subsequent weeks indicate observed return during that calendar week, not necessarily consecutive weekly activity. A calendar-week return is not an exact seven-day post-acquisition measure. Sample dates cover 13 full weeks (Nov 1 through Jan 30) plus one partial week (Jan 31); retain partial-week observed counts but set reported retention_rate to NULL for incomplete activity weeks to avoid treating censoring as churn. Last partial cohort is retained in enrollment counts but has no complete-week rate. The cohort population totals 270,154; enrollment counts must equal active users in week 0; later active counts cannot exceed cohort size. Pooled rates weight by eligible cohort users and denominators may change with age, so cross-age comparisons require caution. The owner executed and validated the retention mart, acceptance and analysis scripts.

## Weekly retention acceptance results

Owner-executed checks: 105 cohort-week rows and distinct keys, 14 cohorts, 270,154 enrolled users matching the dimension, 14 partial-week rows, zero invalid enrollment/population/partial-rate/complete-rate rows. Complete-week enrollment is 267,942; 2,212 users belong to the incomplete final cohort. Seventeen views are validated.

| Week | Eligible cohorts | Eligible users | Active users | Retention % |
|---:|---:|---:|---:|---:|
| 0 | 13 | 267942 | 267942 | 100 |
| 1 | 12 | 248382 | 10600 | 4.2676 |
| 2 | 11 | 227600 | 4341 | 1.9073 |
| 3 | 10 | 206148 | 2780 | 1.3485 |
| 4 | 9 | 183374 | 2200 | 1.1997 |
| 5 | 8 | 166835 | 1406 | 0.8427 |
| 6 | 7 | 149005 | 944 | 0.6335 |
| 7 | 6 | 123852 | 567 | 0.4578 |
| 8 | 5 | 95783 | 437 | 0.4562 |
| 9 | 4 | 73792 | 385 | 0.5217 |
| 10 | 3 | 54155 | 263 | 0.4856 |
| 11 | 2 | 36310 | 153 | 0.4214 |
| 12 | 1 | 20078 | 82 | 0.4084 |

Observed weekly return rates are low, but this does not establish permanent churn, lifetime repeat purchase, or causal explanations. Cohort eligibility changes across ages; Week 12 reflects only one cohort. Week 0 is enrollment, not return.

## M05 — Product and acquisition performance marts (implemented)

Product mart grain: representative purchase date and valid product ID. Include only complete item lines with positive quantity and nonnegative price/revenue. Report units, line count, distinct candidate transactions containing the product and candidate item revenue. Product dimension contains all usable IDs observed in raw purchase items, so the number of sold products in the consolidated mart may be smaller. Item revenue is distinct from candidate transaction revenue and unresolved-ID events are excluded. Transactions containing a product are non-additive across products. Canonical descriptive attributes remain in dim_products. Owner-validated eligibility preserved all 13,274 lines and USD 308,751 item revenue; 19,530 units and 789 sold products.

Acquisition mart grain: first observed session date, user acquisition attribute combination, and first observed device attribute combination. Aggregate candidate purchases by session before joining to the session funnel, avoiding fan-out. Include sessions with no purchases. Attribute the candidate revenue to the session date and its first-event acquisition/device context, not necessarily the actual purchase date or session marketing channel. Full-window totals must match 360,129 sessions, 4,848 converting sessions, 77,020 product views, 14,380 ordered carts, 5,187 ordered checkouts, 2,778 ordered completions, 4,466 candidate transactions and USD 308,830 candidate revenue. Conditional rates must be recomputed from counts across selected segments; revenue per session excludes unresolved-ID revenue. Validate composite grain, zero orphans and funnel monotonicity. The owner executed and validated both marts and all three business analyses. No inference of causal channel or device impact; no advertising spend, ROAS or CAC data.

## Performance mart acceptance results

Owner-executed results: 8,753 product-day rows and distinct keys, 789 products, 13,274 lines, 19,530 units, USD 308,751 item revenue and zero product orphan rows. 18,765 acquisition segment rows and distinct keys, 360,129 sessions, 4,848 converting sessions, 77,020 product views, 14,380 ordered carts, 5,187 ordered checkouts, 2,778 ordered completions, 4,466 candidate transactions, USD 308,830 candidate revenue, zero orphan rows and zero invalid funnel segments. All established baselines reconcile. 19 validated views (3 Silver, 7 dimensions, 4 facts, 5 marts). Initial SQL analytical layer complete; Power BI serving stage pending. See [business findings](business_findings.md) and [dashboard design](dashboard_design.md).

## M07 — Predictive feature layer (implemented)

The dbt-managed development warehouse adds three logical views in dbt_dev_gold: ml_session_behaviour (eligibility, first 180 seconds of activity and target), ml_session_history (30-day historical session and purchase features), and ml_purchase_propensity (one row per eligible session, contextual dimension joins). The combined dataset has 20,077 rows and 31 candidate predictors. The published notebook selects 11 predictors and uses a chronological fitting/validation/test split with a 24-hour outcome horizon and purged boundaries.

```mermaid
flowchart LR
    A[Gold fact_events and fact_sessions] --> B[ml_session_behaviour]
    A --> C[ml_session_history]
    D[Gold fact_purchases] --> C
    B --> C
    B --> E[ml_purchase_propensity]
    C --> E
    F[Contextual dimensions] --> E
    E --> G[Colab regression notebook]
```

This is an offline historical feature dataset, not a live serving endpoint. Historical session completion and consolidation are retrospective proxies; stricter point-in-time availability must be verified before production use. The original Gold views continue serving Power BI. See [predictive analytics](predictive_analytics.md) for results, split rules and limitations.
