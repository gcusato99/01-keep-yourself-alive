# M07 — Predictive analytics

## Objective and scope

Predict a subsequent purchase within the same observed session and within 24 hours after the prediction point (180 seconds after the first observed event). Require activity during seconds 150–180 and no observed purchase by the cutoff. This is an introductory comparison of ordinary least squares (a linear probability model) and L2-regularized logistic regression, not a production deployment.

## Data and features

The public obfuscated GA4 sample covers November 2020–January 2021. Three dbt views in dbt_dev_gold implement behavioural eligibility and features, a rolling 30-day history, and combined features/context. The feature dataset contains 20,077 unique sessions, 17,602 pseudonymous IDs, 2,070 positives and 31 candidate predictors. The notebook uses 11 original predictors: event count, product view count, interaction recency, previous sessions, visit recency, cart, checkout, payment information, previous-session indicator, weekday and device type. No identifier is a model input.

Missing visit recency is encoded as 31 days (a sentinel, not an actual visit date). Numerical inputs are standardized and categorical inputs one-hot encoded with a reference category (Friday and desktop). Binary inputs pass through. The resulting 17 columns are fitted on training only. Candidate feature selection was informed by prior December exploratory work, including validation-period observations; January was reserved for final evaluation. This is an exploratory learning project.

## Temporal evaluation

| Partition | Sessions | Purchases |
|---|---:|---:|
| Fitting | 9,212 | 1,130 |
| Validation | 2,316 | 211 |
| January test | 8,164 | 700 |
| Excluded boundary | 385 | 29 |

November provides historical warm-up. UTC validation starts December 21 and test starts January 1; exclude rows whose 24-hour label windows cross the relevant boundaries. The models were fitted on the fitting partition only, selected by validation AP and evaluated without refitting on January. Thresholds of 0.20 for both models maximize validation F1 among the tested grid. Logistic C=0.1 was selected from 0.1, 1, 10. Dummy predicts the fitting prevalence; checkout rule scores are binary, not probability estimates.

## Saved notebook results

| Metric | Linear | Logistic |
|---|---:|---:|
| Validation AP | 0.3140 | 0.3035 |
| January AP | 0.3305 | 0.3194 |
| January ROC-AUC | 0.8095 | 0.8091 |
| January RMSE (probability scores) | 0.2607 | 0.2608 |
| January Brier skill vs fitting-prior dummy | 14.79% | 14.69% |
| January precision | 27.67% | 30.67% |
| January recall | 53.71% | 43.86% |
| January F1 | 0.3652 | 0.3610 |
| January targeted sessions | 1,359 | 1,001 |

Linear raw training R² = 0.1536; adjusted training R² = 0.1520; raw validation R² = 0.1187; raw January R² = 0.1329. Raw January RMSE = 0.2607. R² measures squared error relative to the evaluation mean, not causal explanation. Ranking and R² use raw linear scores; probability error metrics clip them to [0,1]. Logistic test log-loss skill vs fitting-prior dummy is 0.1857, not ordinary R².

January dummy AP = 0.0857; checkout-rule AP = 0.1417. Linear was selected on December AP. It identifies 376 of 700 purchasers while targeting 16.65% of eligible sessions, with lift 3.23 relative to random targeting. Checkout identifies 105 purchasers among 229 targeted sessions, so comparisons depend on capacity and precision/recall trade-offs.

Checkout coefficient is +0.2660 in the linear model and logistic odds ratio is 3.4746, conditional on other inputs. Numerical coefficients represent one standardized unit. Associations are not causal.

## Limitations and future work

- 496 of 8,164 raw linear test predictions (6.08%) are outside [0,1]. Logistic scores are naturally bounded.
- Mean January predictions (clipped linear 10.68%, logistic 10.56%) exceed actual conversion 8.57%; full calibration was not established.
- Only one historical test month and a selected eligible population; repeated pseudonymous IDs may occur across partitions. Historical absence is not proof of a new customer.
- Historical session completion and consolidated purchase information are retrospective proxies; stricter as-of availability and source boundary checks are required before production. A manual check found zero later observations for included historical transactions, but does not prove complete absence of leakage.
- No live inference, intervention, or causal uplift evaluation was performed.
- Future work may compare nonlinear classifiers (decision trees, random forest, boosting), use longer history, and test commercial interventions in controlled experiments.

The published notebook intentionally emphasizes foundational statistical methodology and interpretability. Results are taken from the owner's saved execution outputs, not independently rerun against BigQuery.

[Executed notebook](../ml/notebooks/01_purchase_propensity.ipynb).
