# Predictive analytics

The [executed purchase propensity notebook](notebooks/01_purchase_propensity.ipynb) compares Linear Regression and L2-regularized Logistic Regression on the validated dbt feature dataset. It uses Google Colab, BigQuery and scikit-learn.

## Reproduce

1. Deploy the dbt models and run the ML tests (see [dbt guide](../dbt/README.md)).
2. Open the notebook in Google Colab and authenticate with an authorized Google Cloud account.
3. Replace the project ID and dataset references with your own deployment if needed.
4. Execute the cells in order. Review BigQuery processing quotas before querying views.

The recorded runtime used pandas 2.2.3 and scikit-learn 1.6.1. The dependency list is partial, not a complete environment lock. Colab provides google.colab authentication; it is not a standalone local dependency. Saved charts and plain-text outputs are retained; interactive Colab metadata/HTML is removed for publication.

## Result

Validation-selected linear model: January AP 0.3305, ROC-AUC 0.8095, recall 53.71% at 16.65% targeting coverage. See [methodology and limitations](../docs/predictive_analytics.md). No production deployment or incremental conversion impact is claimed.
