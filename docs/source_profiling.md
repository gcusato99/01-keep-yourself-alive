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

## Next steps

- Inspect nested event parameter keys and validate GA session IDs.
- Investigate item arrays and establish transaction-level grain.
- Validate session keys, duplicate events, transaction identifiers and revenue fields.

## Reproduction

Run [dataset overview](../sql/exploration/01_dataset_overview.sql) [event distribution](../sql/exploration/02_event_distribution.sql), [core completeness](../sql/exploration/03_core_field_completeness.sql) and [source schema](../sql/exploration/04_source_schema.sql) in BigQuery.
