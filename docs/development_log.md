# Keep Yourself Alive

**Project 01 — Digital Product Intelligence Platform**

An end-to-end analytics platform for understanding customer behavior, retention, conversion and commercial performance using public e-commerce event data.

## Learning objective

Keep Yourself Alive is the first project in my data portfolio. Its primary purpose is to develop a practical understanding of modern data architecture by building an end-to-end analytics platform, from raw event data to business intelligence.

The focus is on understanding how the layers fit together: source profiling, cloud data warehousing, SQL transformations, dimensional modeling, data quality validation, analytical marts, and semantic models. The project is an iterative learning exercise rather than a claim of independent mastery of every technology involved.

## AI-assisted development

AI was used for architecture design, code generation, debugging, documentation, and repository management. My role includes project direction, cloud configuration, query execution, data validation, and Power BI implementation.

## Business objective

Provide product managers and analysts with consistent, trustworthy metrics to identify conversion bottlenecks, understand customer engagement and support commercial decisions.

## Data source

[Google Analytics 4 public e-commerce sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset): obfuscated historical event data from the Google Merchandise Store (November 2020–January 2021).

## Implemented architecture

```mermaid
flowchart LR
    A[GA4 public events] --> B[BigQuery source]
    B --> C[SQL and dbt staging]
    C --> D[Dimensional facts and marts]
    D --> E[Power BI dashboard - original SQL views]
    D --> F[dbt ML feature views]
    F --> G[Colab - Linear and Logistic Regression]
```

## MVP

- Explore the source schema and establish data quality constraints.
- Define user, session, purchase and funnel metrics.
- Build reproducible SQL transformations and dimensional data marts.
- Validate key metrics and deliver a Power BI dashboard.

## Planned extensions

A live analytical application, authenticated cloud CI/CD and production inference are possible future extensions. The introductory purchase propensity notebook, dbt transformations, data tests and structural GitHub Actions CI are implemented.

## Project status

Environment setup and initial source profiling complete (M00/M02); business requirements drafted (M01). Initial M03 warehouse architecture complete; the project owner confirms creation of the silver, gold and quality datasets. The sample contains 4,295,584 events, 270,154 observed user identifiers and 360,129 user-session groups. Seventeen reproducible profiling queries document source key validation and financial data quality issues. M04 implementation: silver.stg_events was deployed by the owner and passed all six acceptance checks. Both purchase staging views were deployed by the owner and passed all 14 acceptance checks. Initial Silver staging is complete; the three core Gold dimensions are deployed and validated (92 dates, 270,154 user identifiers, 17 event types). Contextual dimensions are also deployed and validated (49 device, 973 geography and 15 user-acquisition combinations). Event and session facts are deployed and validated: 4,295,584 events, 360,129 sessions, 5,692 represented purchase events in each fact and zero orphan rows. Commercial profiling found 4,466 candidate transactions, USD 308,830 candidate consolidated revenue, USD 21,518 repeated-event revenue and USD 31,817 unresolved-ID raw revenue. All repeated groups agree on normalized commercial payload. Commercial Gold views are deployed and validated: 809 products, 4,466 candidate transactions, 13,274 selected item records, USD 308,751 selected item revenue and zero orphan rows. Initial M04 warehouse is complete (14 validated views). M05 is in progress: daily KPI mart deployed and validated (92 dates, 4,848 converting sessions, 1.3462% observed session conversion, 203.33 seconds average observed duration, USD 69.15 candidate AOV). Nineteen logical views are now validated. The ordered session funnel is deployed and validated (77,020 product-view sessions, 14,380 ordered cart sessions, 5,187 ordered checkout sessions and 2,778 ordered purchase sessions; 0.7714% ordered conversion). Weekly cohort retention is deployed and validated (14 cohorts, 105 cohort-week rows, 270,154 enrolled IDs; complete-week pooled Week 1 return rate 4.2676%). Product and acquisition performance marts are deployed and validated (8,753 product-day rows, 789 sold product IDs, 19,530 units, USD 308,751 candidate item revenue, 18,765 acquisition segments). All five initial analytical marts are complete. M05 Power BI Desktop implementation: eight analytical views imported, six model relationships established, and five report pages built (Executive Overview, Conversion Funnel, Customer Retention, Product Performance, and Acquisition & Devices). Visible full-window headline metrics and selected breakdowns reconcile with BigQuery baselines, with a retention-card formatting adjustment identified. The project owner reports that the conversion page works. The supplied PBIX passed container integrity checks and includes all five report definitions and an embedded model. The reusable theme and report inventory are committed; PBIX upload and independent verification of final filter tests and publication remain pending.

M06 warehouse migration complete: the owner reports all 19 dbt development models and 80 data tests passing in a single integrated build (99 operations). dbt source files and pinned direct dependencies are committed; documentation and lineage were generated locally. GitHub Actions successfully completed credential-free structural validation ([run](https://github.com/gcusato99/01-keep-yourself-alive/actions/runs/48683007685)). CI does not execute BigQuery data tests or deploy to production. The original warehouse remains unchanged; local build artifacts have not been independently inspected.

## M07 — Predictive analytics

Three additional dbt views construct a session-level feature dataset (20,077 eligible sessions, 31 candidate predictors). The owner reports all 18 ML tests passing. Together with M06, the project contains 22 dbt models and 98 test definitions; a combined 22-model build has not been independently verified.

The published Colab notebook compares ordinary Linear Regression and L2-regularized Logistic Regression using 11 interpretable predictors. Models were fitted on earlier December observations, selected on later December validation data, and evaluated on 8,164 held-out January sessions. The validation-selected linear model achieved AP 0.3305, ROC-AUC 0.8095, and recall 53.71% while targeting 16.65% of eligible sessions. These are historical predictive results, not evidence of incremental conversions or production readiness.

The notebook retains saved execution results and charts. AI assisted its implementation and documentation; the owner executed it and reviewed the results. More advanced models are future learning work, not part of the published solution.

## Documentation

- [Predictive analytics methodology and results](docs/predictive_analytics.md)
- [ML module and reproduction guide](ml/README.md)
- [Executed purchase propensity notebook](ml/notebooks/01_purchase_propensity.ipynb)

- [Business requirements](docs/business_requirements.md)
- [Source profiling and findings](docs/source_profiling.md)
- [Warehouse architecture and logical ERD](docs/architecture.md)
- [Initial business findings](docs/business_findings.md)
- [Power BI report design](docs/dashboard_design.md)
- [Power BI report deliverables](powerbi/README.md)
- [dbt implementation and validation checkpoint](docs/dbt_implementation.md)
- [Power BI theme](powerbi/Keep_Yourself_Alive_Theme.json)
- [Power BI measures](docs/power_bi_measures.md)
- [Dataset setup](sql/setup/01_create_datasets.sql)
- [Validated event staging view](sql/staging/01_stg_events.sql)
- [Event staging validation](sql/quality/01_validate_stg_events.sql)
- [Validated purchase-event staging view](sql/staging/02_stg_purchase_events.sql)
- [Validated purchase-item staging view](sql/staging/03_stg_purchase_items.sql)
- [Purchase staging validation](sql/quality/02_validate_purchase_staging.sql)
- [Validated date dimension](sql/gold/01_dim_date.sql)
- [Validated user dimension](sql/gold/02_dim_users.sql)
- [Validated event type dimension](sql/gold/03_dim_event_types.sql)
- [Core dimension validation](sql/quality/03_validate_core_dimensions.sql)
- [Validated device dimension](sql/gold/04_dim_devices.sql)
- [Validated geography dimension](sql/gold/05_dim_geography.sql)
- [Validated traffic source dimension](sql/gold/06_dim_traffic_source.sql)
- [Contextual dimension validation](sql/quality/04_validate_context_dimensions.sql)
- [Validated event fact](sql/gold/07_fact_events.sql)
- [Validated session fact](sql/gold/08_fact_sessions.sql)
- [Event/session fact validation](sql/quality/05_validate_event_session_facts.sql)
- [Commercial payload and revenue profiling](sql/exploration/16_commercial_payload_and_revenue.sql)
- [Product attribute profiling](sql/exploration/17_product_attribute_consistency.sql)
- [Validated product dimension](sql/gold/09_dim_products.sql)
- [Validated purchase fact](sql/gold/10_fact_purchases.sql)
- [Validated purchase item fact](sql/gold/11_fact_purchase_items.sql)
- [Commercial fact validation](sql/quality/06_validate_commercial_facts.sql)
- [Validated daily KPI mart](sql/marts/01_mart_daily_kpis.sql)
- [Daily KPI validation](sql/quality/07_validate_daily_kpis.sql)
- [Validated ordered session funnel](sql/marts/02_mart_session_funnel.sql)
- [Session funnel validation](sql/quality/08_validate_session_funnel.sql)
- [Validated weekly cohort retention](sql/marts/03_mart_customer_retention.sql)
- [Retention validation](sql/quality/09_validate_customer_retention.sql)
- [Weekly retention analysis](sql/analysis/01_weekly_retention.sql)
- [Validated product performance mart](sql/marts/04_mart_product_performance.sql)
- [Validated acquisition performance mart](sql/marts/05_mart_acquisition_performance.sql)
- [Performance mart validation](sql/quality/10_validate_performance_marts.sql)
- [Top products analysis](sql/analysis/02_top_products.sql)
- [Device performance analysis](sql/analysis/03_device_performance.sql)
- [Acquisition performance analysis](sql/analysis/04_acquisition_performance.sql)

## License

See the repository license, if provided. Source data is governed by its own terms.
