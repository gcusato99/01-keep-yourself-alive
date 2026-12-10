# M06 — dbt implementation

Status: all 19 development models and 80 data tests reported passing by the project owner in staged builds on 2026-12-10. Local dbt files, generated artifacts and test logs have not yet been uploaded or independently inspected. A clean integrated build, repository synchronization and CI validation remain pending.

## Objective

Convert the manually managed BigQuery SQL transformations into a reproducible dbt Core project without changing their business logic or disrupting the Power BI report.

## Architecture and environment

- Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, restricted to 2020-11-01 through 2021-01-31.
- Existing Silver and Gold datasets remain the report's data source.
- Development target: `dbt_dev`; custom schemas resolve to `dbt_dev_silver` and `dbt_dev_gold`.
- Google Cloud project: `keep-yourself-alive-gc`; location US.
- Materialization: logical views. One execution thread initially.
- Authentication: OAuth using local Application Default Credentials. Do not commit credentials.
- Local environment: Windows Anaconda, Python 3.11, dbt Core and dbt-bigquery. The owner reported successful BigQuery access after pinning pandas to 2.3.3; exact environment versions should be captured from the working installation before preparing CI. The dbt Python interface was used on the owner's machine; the standalone executable remains blocked by Windows application control.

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

## Remaining acceptance criteria

1. Review local project files and capture package versions; exclude credentials, local profiles, logs, target artifacts and installed packages from source control.
2. Commit and push the dbt models, tests, configuration and reproducibility instructions.
3. Generate dbt documentation and inspect the lineage graph. Export a manifest or selected non-sensitive evidence if useful; do not assume generated artifacts are safe to publish without review.
4. Perform an integrated build against the isolated development target, subject to BigQuery Sandbox query quotas; capture the final model/test summary.
5. Establish GitHub Actions CI for credential-free project parsing/validation first. This is a proposed design, not an installed or verified workflow. A cloud-connected build/test workflow would require an authorized Google Cloud identity, scoped permissions, quota controls, and isolated datasets; prefer short-lived credentials over stored service-account keys if implemented.
6. Keep the existing Power BI connection unchanged until any future migration is separately approved and validated.

## References

- [Original architecture and baselines](architecture.md)
- [SQL transformations](../sql/)
- [Power BI report](../powerbi/README.md)
