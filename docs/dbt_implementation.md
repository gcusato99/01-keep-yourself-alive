# M06 — dbt implementation

Status: M06 complete as of 2026-12-11. The project owner reports a successful full integrated build (19 models and 80 tests; 99 operations). The dbt source files are committed, the owner supplied a screenshot of generated lineage, and GitHub Actions run 48683007685 completed successfully. Local run_results artifacts have not been independently inspected.

## Objective

Convert the manually managed BigQuery SQL transformations into a reproducible dbt Core project without changing their business logic or disrupting the Power BI report.

## Architecture and environment

- Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, restricted to 2020-11-01 through 2021-01-31.
- Existing Silver and Gold datasets remain the report's data source.
- Development target: `dbt_dev`; custom schemas resolve to `dbt_dev_silver` and `dbt_dev_gold`.
- Google Cloud project: `keep-yourself-alive-gc`; location US.
- Materialization: logical views. One execution thread initially.
- Authentication: OAuth using local Application Default Credentials. Do not commit credentials.
- Local environment: Windows Anaconda, Python 3.11, dbt Core and dbt-bigquery. The owner reported successful BigQuery access after pinning pandas to 2.3.3; verified local versions: Python 3.11.18, dbt-core 1.12.8, dbt-bigquery 1.12.5, pandas 2.3.3, db-dtypes 1.9.0. The four direct dependencies are pinned in dbt/requirements.txt; transitive dependencies are not fully locked. The dbt Python interface was used on the owner's machine; the standalone executable remains blocked by Windows application control.

## Models and validation checkpoints

| Layer | Models | Tests reported passing |
|---|---:|---:|
| Silver staging | 3 | 18 |
| Initial dimensions | 6 | 13 |
| Event and session facts | 2 | 27 |
| Commercial dimension and facts plus analytical marts | 8 | 22 |
| Total | 19 | 80 |

These counts describe distinct planned test definitions from the staged migration, as reported passing by the owner; they are not an independently inspected final manifest or run_results artifact.

The project includes source declarations, SQL models using source/ref dependencies, YAML model descriptions and generic tests, and singular SQL tests adapted from the original quality queries. Structural checks include unique/non-null keys, allowed classifications, and referential integrity; business checks include source counts, transaction reconciliation, funnel ordering, cohort eligibility, and product/acquisition aggregates.

## Baselines

- 4,295,584 recorded events and 360,129 observed sessions.
- 4,466 candidate transactions and USD 308,830 candidate revenue.
- 13,274 selected purchase item lines and USD 308,751 item revenue.
- 4,848 converting sessions and 2,778 strict ordered funnel completions.
- 270,154 observed pseudonymous users and 105 cohort-week observations.
- 8,753 product-day rows and 18,765 acquisition segment rows.

The fixed historical snapshot permits exact baseline tests. These are not appropriate as unchanged row-count expectations for a continuously growing production source. Candidate transactions are not independently verified orders.

## Final acceptance and limitations

- dbt models, tests and configuration committed and synchronized.
- Documentation generated locally; lineage screenshot inspected.
- Full integrated BigQuery build reported successful by the owner (99 operations).
- [GitHub Actions CI](https://github.com/gcusato99/01-keep-yourself-alive/actions/runs/48683007685) completed successfully; checks dependency compatibility and parses the dbt project using a credential-free placeholder profile.
- CI does not execute warehouse SQL or data tests, and automated deployment is not implemented. Authenticated cloud CI/CD is a possible future extension requiring scoped permissions, quota controls and isolated datasets.
- Power BI remains connected to the original warehouse. Migration to the dbt-managed datasets would require separate approval and validation.
- Raw local execution artifacts are not committed; the full build result is owner-reported.

## References

- [Original architecture and baselines](architecture.md)
- [SQL transformations](../sql/)
- [Power BI report](../powerbi/README.md)

## M07 extension

Three additional view models in models/ml are deployed to dbt_dev_gold. The owner reports successful execution of 15 generic and three singular ML tests (18 total); the final feature dataset reconciles to 20,077 rows, 2,070 positives, 11,757 December development rows, 8,164 January test rows and 156 outer boundary exclusions. An internal December split is implemented in Python.

The combined repository now contains 22 models and 98 test definitions (19+3 models, 80+18 tests). M06 and M07 test results were reported separately; no new integrated full build is claimed. CI remains credential-free structural validation only. See [M07 methodology](predictive_analytics.md).
