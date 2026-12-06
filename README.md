# Keep Yourself Alive

**Project 01 — Digital Product Intelligence Platform**

An end-to-end analytics platform for understanding customer behavior, retention, conversion and commercial performance using public e-commerce event data.

## Business objective

Provide product managers and analysts with consistent, trustworthy metrics to identify conversion bottlenecks, understand customer engagement and support commercial decisions.

## Data source

[Google Analytics 4 public e-commerce sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset): obfuscated historical event data from the Google Merchandise Store (November 2020–January 2021).

## Planned architecture

```mermaid
flowchart LR
    A[GA4 public events] --> B[BigQuery source]
    B --> C[SQL staging]
    C --> D[Dimensional data marts]
    D --> E[Power BI dashboard]
    D -. Later phase .-> F[Python predictive models]
    F -. Later phase .-> G[Streamlit app]
```

## MVP

- Explore the source schema and establish data quality constraints.
- Define user, session, purchase and funnel metrics.
- Build reproducible SQL transformations and dimensional data marts.
- Validate key metrics and deliver a Power BI dashboard.

## Planned extensions

dbt transformations and tests, Python-based purchase propensity modeling, automated checks with GitHub Actions, and an analytical application.

## Project status

Environment setup and initial source profiling complete (M00/M02); business requirements drafted (M01). M03 warehouse architecture in progress; the project owner confirms creation of the silver, gold and quality datasets. The sample contains 4,295,584 events, 270,154 observed user identifiers and 360,129 user-session groups. Fifteen reproducible profiling queries document source key validation and financial data quality issues. M04 has started: silver.stg_events was deployed by the owner and passed all six acceptance checks. Purchase-event and item staging views and their validation query are drafted, pending execution. No dashboard or model has been implemented yet.

## Documentation

- [Business requirements](docs/business_requirements.md)
- [Source profiling and findings](docs/source_profiling.md)
- [Warehouse architecture and logical ERD](docs/architecture.md)
- [Dataset setup](sql/setup/01_create_datasets.sql)
- [Validated event staging view](sql/staging/01_stg_events.sql)
- [Event staging validation](sql/quality/01_validate_stg_events.sql)
- [Purchase-event staging draft](sql/staging/02_stg_purchase_events.sql)
- [Purchase-item staging draft](sql/staging/03_stg_purchase_items.sql)
- [Purchase staging validation](sql/quality/02_validate_purchase_staging.sql)

## License

See the repository license, if provided. Source data is governed by its own terms.
