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

The supplied screenshot shows only the ten most frequent event names; the other seven remain to be inspected.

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

The BigQuery editor estimated 138.05 MB processed for the distribution query; this is not a measured billed volume.

## Interpretation and limitations

Page view, engagement and scroll events account for approximately 67.6% of event records. Counts by event name are not ordered funnel stages. Distinct pseudonymous identifiers are not necessarily distinct people. The ratio of all events to distinct non-null identifiers is not a per-user mean until missing identifiers are evaluated. A session_start event count is not a validated session count.

## Next steps

- Inspect all event types, particularly purchase and other commerce events.
- Profile missing identifiers and nested GA session IDs.
- Inspect event parameter and item schemas before designing the warehouse.
- Validate session keys, duplicate events, transaction identifiers and revenue fields.

## Reproduction

Run [dataset overview](../sql/exploration/01_dataset_overview.sql) and [event distribution](../sql/exploration/02_event_distribution.sql) in BigQuery.
