# Keep Yourself Alive — dbt

A reproducible BigQuery transformation project using 19 logical views and 80 planned data tests, reported passing in staged local builds.

## Setup

Use Python 3.11 (local validation: 3.11.18) in an isolated environment. From this directory:

```sh
python -m pip install -r requirements.txt
python -m pip check
```

The four direct dependencies are pinned; transitive dependencies are not fully locked.

Authenticate locally with `gcloud auth application-default login` and configure the intended Google Cloud project. Create a private `profiles.yml` in your user .dbt directory:

```yaml
keep_yourself_alive:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: oauth
      project: YOUR_PROJECT_ID
      dataset: dbt_dev
      location: US
      threads: 1
```

Use a project where you have permission to execute queries and create development views. Never commit credentials or personal profiles.

## Commands

```sh
dbt debug
dbt parse
dbt build
dbt docs generate
dbt docs serve
```

All models are views; the default schema naming convention creates dbt_dev_silver and dbt_dev_gold. Review BigQuery processing quotas before building or testing. The historical GA4 window is fixed, and exact count tests reflect that snapshot.

## CI

GitHub Actions uses Python 3.11 and the pinned direct dependencies to run pip check and dbt parse with the placeholder profile in ci/. It does not authenticate to BigQuery, validate warehouse query execution, execute data tests, or deploy models. The first workflow result must be verified before claiming CI passes.

## Layout

- models/staging: source and three staging views
- models/dimensions: seven dimensions
- models/facts: four fact views
- models/marts: five analytical marts
- tests: nine custom SQL checks; generic tests are declared in model YAML
- migrate_*.py: historical migration utilities, not required for normal builds

See [implementation documentation](../docs/dbt_implementation.md) for validation baselines and remaining acceptance criteria.
