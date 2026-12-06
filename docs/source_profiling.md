# Source profiling

## Initial results

Observed from queries executed by the project owner in BigQuery Studio. Source: public obfuscated GA4 e-commerce sample.

| Metric | Value |
|---|---:|
| First event date | 2020-11-01 |
| Last event date | 2021-01-31 |
| Total events | 4,295,584 |
| Distinct non-null pseudonymous user IDs | 270,154 |
| Distinct event names | 17 |

## Event distribution

All 17 event types are now recorded. The event counts reconcile exactly to the source total of 4,295,584.

| Event | Events | Distinct user IDs | Share (%) |
|---|---:|---:|---:|
| page_view | 1350428 | 269792 | 31.44 |
| user_engagement | 1058721 | 213004 | 24.65 |
| scroll | 493072 | 138098 | 11.48 |
| view_item | 386068 | 61252 | 8.99 |
| session_start | 354970 | 267116 | 8.26 |
| first_visit | 257462 | 257314 | 5.99 |
| view_promotion | 190104 | 102443 | 4.43 |
| add_to_cart | 58543 | 12545 | 1.36 |
| begin_checkout | 38757 | 9715 | 0.90 |
| select_item | 31007 | 13180 | 0.72 |
| view_search_results | 26172 | 14449 | 0.61 |
| add_shipping_info | 19722 | 9714 | 0.46 |
| add_payment_info | 13899 | 5751 | 0.32 |
| select_promotion | 9450 | 8164 | 0.22 |
| purchase | 5692 | 4419 | 0.13 |
| click | 1446 | 1010 | 0.03 |
| view_item_list | 71 | 44 | 0.00 |

The BigQuery editor estimated 138.05 MB processed for the distribution query; this is not a measured billed volume.

## Interpretation and limitations

Page view, engagement and scroll events account for approximately 67.6% of event records. Counts by event name are not ordered funnel stages. Distinct pseudonymous identifiers are not necessarily distinct people. All user_pseudo_id values were found non-null; the observed mean is approximately 15.90 events per pseudonymous ID. Purchase events number 5,692, associated with 4,419 distinct IDs (1.64% of all observed IDs); these are not validated transactions or a session conversion rate. A session_start event count is not a validated session count.

## Core field completeness

All 4,295,584 rows were checked. Missing counts for user_pseudo_id, event_name, event_timestamp and event_date were all zero. This demonstrates non-null completeness only; validity and uniqueness are not established. The editor estimated 211.79 MB processed for this query.

## Schema observations

The 2021-01-31 daily table has 23 top-level columns. event_date is STRING; event_timestamp is INT64. event_params is an ARRAY of STRUCT containing a STRING key and nested value with string_value, int_value, float_value and double_value fields. device, geo, traffic_source and ecommerce are STRUCTs; items is an ARRAY of STRUCT. No top-level session ID is present. ecommerce contains transaction_id and revenue fields; items includes item_id, item_name, quantity, price and item revenue. Schema inspection is limited to one daily table; consistency across dates is not yet verified. The editor estimated 10 MB for the schema query.

## Nested parameter profiling

On 2021-01-31, 28 parameter names were observed. ga_session_id and ga_session_number each had 26,489 occurrences with integer values; page_location had 26,489 string values. session_engaged had 24,183 occurrences: 21,601 strings and 2,582 integers. Normalize only after inspecting actual values. page_referrer had 20,550 occurrences but only 6,772 populated string values. all_data, gclid, gclsrc and dclid had no populated values in any of the four profiled value fields. Source, medium and campaign each had 6,436 string values; these event parameters should not be conflated with user-level traffic_source. Results are limited to one day.

Session extraction via a correlated subquery preserved event grain in the sample. Multiple event names can share a timestamp; a timestamp alone is not an event key. The sample is not ordered, so chronological analyses must explicitly order by event_timestamp and account for ties. Session IDs are obfuscated identifiers, not reliable timestamps.

## Session parameter quality

Full-period checks returned 4,295,584 events, zero missing integer session IDs, zero events with duplicate session parameter keys, zero non-positive session IDs and 100% completeness. Each observed event has exactly one positive integer session ID. This is a structural check, not proof of semantic correctness.

The proposed session grain is one row per (user_pseudo_id, session_id). Validate global ID reuse, session start multiplicity and duration before finalizing. Editor estimates for exercises 5–7 were 7.7 MB, 6.24 MB and 811.04 MB respectively, not measured billed usage.

## Session granularity

| Metric | Observed value |
|---|---:|
| Distinct (user_pseudo_id, session_id) combinations | 360129 |
| Distinct session IDs | 349545 |
| Sessions without a start event | 5272 |
| Sessions with multiple start events | 105 |
| Average events per session | 11.93 |
| Average observed duration (seconds) | 203.33 |
| Maximum observed duration (seconds) | 402477.090792 |

Grouping only by session_id would collapse 10,584 user-session combinations (2.94% of the composite groups). Adopt the composite business key for observed sessions. Start event multiplicity makes counting start events unreliable. Elapsed time is measured between observed first and last events, not active engagement time. Missing starts, repeated starts and long time spans require profiling; preserve and flag anomalies before deciding exclusions.

## Transaction quality

| Metric | Observed value |
|---|---:|
| Purchase events | 5692 |
| Distinct non-null transaction IDs | 4452 |
| Missing transaction IDs | 23 |
| Empty transaction IDs | 0 |
| Missing USD purchase revenue | 0 |
| Negative USD purchase revenue | 0 |
| Purchase events with empty items arrays | 2 |
| Raw purchase revenue USD | 362165.00 |

There are 5,669 non-null ID purchase events and 1,217 occurrences beyond the first per non-null transaction ID. This is not a count of confirmed duplicate purchases. Investigate identifier reuse across users and sessions, placeholder IDs, revenue consistency, item arrays and timestamp differences before deduplicating. Raw revenue is an event-level sum, not a validated transaction-level KPI. Preserve missing-ID events in staging and establish a documented disposition rather than fabricating transaction identifiers.

## Repeated transaction identifiers

Exercise 10 (top 30 repeated non-null IDs, not an exhaustive grouping report) revealed that the exact placeholder "(not set)" occurs in 883 purchase events, spanning 767 users, 792 user-session pairs, 149 revenue values, 401 serialized item payloads and 883 timestamps, with revenue between USD 0 and 998. Combined with 23 NULL IDs, 906 of 5,692 purchase events (15.92%) have a known unusable transaction ID. The remaining 4,786 purchase events have 4,451 distinct other IDs; 335 occurrences beyond the first per remaining ID are not confirmed duplicates.

| Example ID | Events | Users | Sessions | Distinct revenue values | Distinct item payloads | Distinct timestamps | Revenue range USD |
|---|---:|---:|---:|---:|---:|---:|---|
| 333223 | 3 | 2 | 2 | 2 | 3 | 3 | 57–71 |
| 43463 | 3 | 2 | 2 | 2 | 3 | 3 | 28–128 |
| 119233 | 4 | 1 | 1 | 1 | 4 | 4 | 177–177 |
| 940161 | 3 | 1 | 1 | 1 | 1 | 3 | 75–75 |

Non-placeholder IDs are reused across users, and repeated events within a user-session can share revenue but vary in item payload or time. Serialized item payload differences may be metadata or ordering differences, not necessarily different products. Preserve purchase event records, flag known invalid IDs, and investigate composite keys and financial consistency before consolidating or claiming validated transaction revenue. The obfuscated sample does not provide authoritative order-level ground truth.

## Session duration distribution

| Metric | Observed value |
|---|---:|
| Total user-session groups | 360129 |
| Zero duration | 53863 |
| Over 30 minutes | 7520 |
| Over 1 hour | 1190 |
| Over 24 hours | 3 |
| Approximate median seconds | 14.005889 |
| Approximate P90 seconds | 610.149764 |
| Approximate P95 seconds | 1192.196957 |
| Approximate P99 seconds | 2423.507982 |

The distribution is strongly right-skewed; the median is far below the mean (203.33 seconds). Zero elapsed spans affect 14.96% of groups and spans above 24 hours affect only 3 groups. Thresholds overlap. Preserve observed durations and flag extreme spans; do not infer actual engagement time or delete sessions solely from elapsed time. The 30-minute threshold is a descriptive duration threshold, not an inactivity timeout test.

## Composite transaction key

| Metric | Observed value |
|---|---:|
| Candidate user-transaction groups | 4466 |
| Purchase events with usable IDs | 4786 |
| Repeated groups | 314 |
| Groups with multiple sessions | 0 |
| Groups with multiple revenue values | 0 |
| Groups with multiple serialized item payloads | 287 |
| Raw revenue of usable-ID events USD | 330348.00 |

The candidate (user_pseudo_id, transaction_id) key resolves observed session and revenue conflicts for usable IDs. There are 320 additional events beyond the first per group. Of 314 repeated groups, 287 (91.40%) have varying serialized item payloads; commercial differences must be distinguished from array order and metadata differences. A single revenue per group is a candidate consolidation rule, not independently verified order-level ground truth. Raw revenue for the 906 missing/placeholder-ID purchase events is USD 31,817 (difference of raw totals), to be reported separately pending validation.

## Purchase item quality

| Metric | Observed value |
|---|---:|
| Raw item lines | 16003 |
| Distinct raw item IDs | 810 |
| Missing item IDs | 0 |
| Placeholder item IDs | 448 |
| Missing item names | 0 |
| Missing quantities | 448 |
| Non-positive quantities | 0 |
| Missing USD prices | 448 |
| Negative USD prices | 0 |
| Missing USD item revenue | 448 |
| Raw item revenue USD | 362110.00 |

Placeholder IDs affect 2.80% of item lines. Identical counts of missing quantity, price and revenue do not establish that they occur on the same records. The 810 raw distinct IDs include placeholder values. Do not impute missing commercial attributes as zeros. The raw event revenue sum is USD 362,165; raw item revenue is USD 362,110, a net difference of USD 55 (0.0152%). Aggregate agreement does not imply per-event reconciliation; missing values and offsetting discrepancies may mask issues.

## Event-grain revenue reconciliation

| Metric | Observed value |
|---|---:|
| Purchase events | 5692 |
| Purchases without items | 2 |
| Purchases with missing item revenue | 448 |
| Incomplete placeholder item lines | 448 |
| Reconciled purchases (complete item revenue, tolerance USD 0.01) | 4241 |
| Unreconciled purchases (complete item revenue) | 1001 |
| Sum of measurable absolute differences USD | 1099.00 |
| Maximum measurable absolute difference USD | 4.00 |

All 448 placeholder item lines coincide with missing quantity, USD price and USD revenue, consistent with the earlier individual missing counts. Preserve raw rows and flag incomplete placeholders; exclude them from product-level commercial metrics requiring valid product attributes. The four purchase reconciliation categories reconcile to 5,692 events. The sum and maximum of absolute differences ignore NULL differences and can include partial item sums; they are not complete measures of discrepancy for incomplete purchases. Retain event purchase revenue and item revenue separately, expose reconciliation status and do not manufacture balancing adjustments. The one-cent tolerance is a provisional design choice. The sample is obfuscated and lacks independent order-level truth.

## Event key validation

The composite (user_pseudo_id, session_id, event_timestamp, event_name) uniquely identifies all 4,295,584 observed events. Distinct keys: 4,295,584; repeated keys: 0; excess occurrences: 0; maximum multiplicity: 1. Accept this observed business key for the historical sample and generate a deterministic surrogate identifier from an unambiguous serialization of the four fields. Retest uniqueness during transformations. A purchase item observation can use the originating event key plus the array offset, preserving distinct lines even when product IDs repeat.

## M02 conclusion and deferred implementation checks

Initial source profiling is complete for the MVP. Move to M03 warehouse design. Remaining implementation checks include candidate consolidated revenue separately from unresolved-ID revenue, commercial payload comparisons before selecting representative purchase items, product ID attribute consistency, cross-date schema consistency, and normalization of mixed session_engaged values. These are not treated as resolved. Transaction-level KPIs remain provisional.

## Reproduction

Run [dataset overview](../sql/exploration/01_dataset_overview.sql), [event distribution](../sql/exploration/02_event_distribution.sql), [core completeness](../sql/exploration/03_core_field_completeness.sql), [source schema](../sql/exploration/04_source_schema.sql), [parameter profiling](../sql/exploration/05_event_parameters.sql), [session extraction](../sql/exploration/06_session_extraction.sql), [session quality](../sql/exploration/07_session_data_quality.sql), [session granularity](../sql/exploration/08_session_granularity.sql), [transaction quality](../sql/exploration/09_transaction_quality.sql), [repeated transaction IDs](../sql/exploration/10_repeated_transaction_ids.sql), [session duration distribution](../sql/exploration/11_session_duration_distribution.sql), [composite transaction key](../sql/exploration/12_composite_transaction_key.sql), [item data quality](../sql/exploration/13_item_data_quality.sql), [revenue reconciliation](../sql/exploration/14_revenue_reconciliation.sql), and [event key validation](../sql/exploration/15_event_key_validation.sql) in BigQuery.

## M04 follow-up: commercial payload and product consistency

Exercises 16 and 17 were run by the project owner. All 314 repeated candidate groups agree on normalized commercial item payload (ID, variant, quantity, USD price and revenue; order ignored, multiplicity preserved). Zero unsafe revenue groups; zero commercial payload conflicts. 4,466 candidate transactions consolidate USD 330,348 raw usable-ID event revenue to USD 308,830, with USD 21,518 repeated-event revenue. USD 31,817 remains unresolved-ID raw revenue. These sum back to USD 362,165. This supports an analytical consolidation policy, not independently verified sales.

809 usable product IDs, 15,555 valid-ID item observations, 154 products with descriptive attribute conflicts, one with name conflicts, zero incomplete name lines and maximum three attribute combinations per product. Canonical dimension policy in [architecture](architecture.md). Reproduce with [commercial payload profiling](../sql/exploration/16_commercial_payload_and_revenue.sql) and [product attribute consistency](../sql/exploration/17_product_attribute_consistency.sql).
