# Keep Yourself Alive | E-commerce conversion analysis

**Where do shoppers leave the purchase funnel?** The biggest drop came between viewing a product and adding it to the cart. Only 18.67% progressed. I would start by comparing this step across devices and product categories before testing changes to product pages.

![Conversion summary for 360,129 sessions, with 81.33% drop-off from product view to cart](docs/conversion-summary.svg)

[Business findings](docs/business_findings.md) · [Power BI report](powerbi/Keep_Yourself_Alive.pbix?raw=true) · [SQL and dbt modelling](docs/dbt_implementation.md) · [Data quality checks](docs/source_profiling.md)

**My contribution:** I directed the project, configured BigQuery, ran queries, validated results and built the five-page Power BI report. The development notes below describe where I used AI assistance.

## Data and methods

| Source scale | Warehouse | Serving |
|---|---|---|
| 4.30M observed events | 22 dbt views | 5 Power BI report pages |
| 360,129 observed sessions | 98 data test definitions | 2 regression models |
| 270,154 pseudonymous user IDs | BigQuery / SQL | Python / Colab |

Source: [Google Analytics 4 public e-commerce sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset), November 2020–January 2021, obfuscated Google Merchandise Store data.

## Architecture

```mermaid
flowchart LR
    A[Public GA4 events] --> B[BigQuery source]
    B --> C[Original SQL staging and Gold marts]
    C --> D[Power BI Desktop]
    B --> E[dbt Silver staging]
    E --> F[dbt Gold dimensions and facts]
    F --> G[dbt analytical marts]
    F --> H[dbt purchase propensity features]
    H --> I[Colab regression notebook]
    J[GitHub Actions] -. parse and dependency checks .-> E
```

The original SQL views continue serving Power BI. dbt reproduces their transformations in separate development schemas and adds the predictive feature layer; the source data is not duplicated.

**Stack:** BigQuery, SQL, dbt Core, Power BI, DAX, Python, pandas, scikit-learn, Google Colab, Git and GitHub Actions.

## Key analytical findings

| Finding | Result |
|---|---:|
| Observed session conversion | 1.35% |
| Strict ordered funnel completion | 0.77% |
| Product-view to cart drop-off | 81.33% |
| Pooled complete-week Week 1 return rate | 4.27% |
| Candidate consolidated revenue | USD 308,830 |
| Candidate average order value | USD 69.15 |

The largest proportional funnel loss is between product view and cart. Referral leads identifiable user-acquisition media on conversion and candidate revenue per session; organic leads traffic volume. These are descriptive observations, not causal effects. Candidate revenue excludes repeated observations and unresolved transaction IDs; it is not independently verified sales.

[Full business findings](docs/business_findings.md) · [Source quality and reconciliation](docs/source_profiling.md)

## Power BI report

Five pages cover executive KPIs, conversion funnel, customer retention, product performance, and acquisition & devices. The report was built in Power BI Desktop using eight imported analytical views. The downloadable PBIX, theme, model and measure documentation are published. Complete filter-test evidence has not been independently verified.

[Download PBIX](powerbi/Keep_Yourself_Alive.pbix?raw=true) · [Report guide](powerbi/README.md) · [Dashboard design](docs/dashboard_design.md) · [DAX measures](docs/power_bi_measures.md)

## Predictive analytics

A session-level dataset of 20,077 eligible observations supports a comparison of Linear Regression (linear probability model) and L2-regularized Logistic Regression. Eleven predictors describe early browsing activity, observed 30-day visit history, weekday and device. The target is a purchase after the 180-second cutoff, within 24 hours in the same observed session.

The models were fitted and selected using December data and evaluated on 8,164 held-out January sessions. The linear model was selected by validation Average Precision.

| January metric | Linear | Logistic |
|---|---:|---:|
| ROC-AUC | 0.8095 | 0.8091 |
| Average Precision | 0.3305 | 0.3194 |
| Recall at validation-selected threshold | 53.71% | 43.86% |
| Precision | 27.67% | 30.67% |

The selected model identifies 376 of 700 purchasing sessions by targeting 16.65% of eligible sessions (3.23x lift against random selection). Its raw test R² is 0.1329; squared probability error decreases 14.79% versus a fitting-prior dummy. The model has modest predictive power, and 6.08% of raw linear predictions fall outside the probability interval. No incremental conversion impact is claimed.

[Executed notebook](ml/notebooks/01_purchase_propensity.ipynb) · [Methodology and limitations](docs/predictive_analytics.md)

## Repository and reproduction

| Directory | Contents |
|---|---|
| [sql/](sql/) | Source profiling, original warehouse SQL, marts and validation |
| [dbt/](dbt/) | Reproducible transformations, dependencies and data tests |
| [powerbi/](powerbi/) | Published PBIX, theme and report reproduction guide |
| [ml/](ml/) | Executed notebook and runtime dependencies |
| [docs/](docs/) | Requirements, architecture, findings and detailed development history |

1. Configure a US BigQuery project with permission to query the public dataset and create views.
2. Follow the [warehouse architecture](docs/architecture.md) and original SQL dependency order for Power BI, or the [dbt setup guide](dbt/README.md) for the development warehouse.
3. Run data validation and review BigQuery quota/expiry constraints before building.
4. Reproduce the [Power BI report](powerbi/README.md) and run the [Colab notebook](ml/README.md) with authorized cloud access.

The owner reports 80 warehouse tests and 18 predictive feature tests passing in separate builds. [GitHub Actions structural validation](https://github.com/gcusato99/01-keep-yourself-alive/actions/runs/48785823771) passed; it checks dependencies and dbt parsing, not authenticated SQL execution or production deployment. The notebook's saved results have been inspected; it has not been independently rerun against BigQuery.

## Limitations and future work

The historical sample covers only three months. Pseudonymous IDs are not necessarily individual customers, strict funnel ordering excludes some purchasing journeys, and candidate transactions are not verified orders. Predictive results apply only to eligible sessions; historical availability, calibration and longer temporal validation need further investigation. More advanced classifiers and controlled intervention experiments are potential future work. Live inference, production CI/CD and a web application are outside this project's scope.

## Learning objective and AI-assisted development

Keep Yourself Alive is the first project in my data portfolio. Its primary purpose is to understand modern data architecture and how source profiling, warehousing, transformations, data quality, BI and introductory predictive analytics fit together. It is an iterative learning exercise rather than a claim of independent mastery of every technology involved.

AI was used for architecture design, code generation, debugging, documentation, and repository management. My role includes project direction, cloud configuration, query execution, data validation, and Power BI implementation.

[Business requirements](docs/business_requirements.md) · [dbt implementation](docs/dbt_implementation.md) · [Detailed development log](docs/development_log.md)

Source data is governed by its own terms. See the repository license, if provided.
