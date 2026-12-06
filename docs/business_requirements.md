# Business requirements

Status: Draft — to be validated during source exploration.

## Problem and stakeholders

Product managers and business analysts need reliable visibility into user engagement, purchase conversion and revenue across a digital storefront. This independent portfolio project simulates that workflow using public historical data.

## MVP questions

1. How do active users, sessions, purchases and revenue evolve over time?
2. Where do users drop out of the purchase funnel?
3. How do conversion rates vary by device and acquisition channel, where available?
4. Which products generate the most purchase revenue?
5. How many observable users return in subsequent periods?

## Metric definitions (proposed)

| Metric | Proposed definition |
|---|---|
| Active users | Distinct non-null pseudonymous user IDs with at least one recorded event in the period |
| Sessions | Distinct valid combinations of user pseudonymous ID and GA session ID |
| Session conversion | Share of valid sessions with at least one purchase event |
| Funnel | Ordered view_item, add_to_cart, begin_checkout and purchase events within a session |
| Revenue | Observed purchase revenue, reconciled against transaction IDs, currencies and duplicate events |
| Retention | Share of an observable first-seen user cohort returning in later periods |

Definitions must be confirmed against source availability; active users and retention are project-specific and may differ from GA4 UI metrics. First-seen users are not necessarily newly acquired users.

## Acceptance criteria

- Document source schema, grain, date coverage, identifiers and missing values.
- Define reproducible SQL transformations with explicit table grain and join keys.
- Validate uniqueness, missing keys, event counts and purchase/revenue reconciliation.
- Deliver a dashboard with documented metric definitions and filters.
- Document limitations and avoid claiming causal effects from descriptive analysis.

## Constraints

Use public, obfuscated sample data only. Do not upload credentials or employer data. Aim for zero-cost development; check BigQuery query estimates and sandbox constraints. Three months of data limits forecasting and long-term retention analysis.

## Out of scope for the MVP

Real-time ingestion, production deployment, predictive modeling and a web application. These may be added after the MVP is validated.
