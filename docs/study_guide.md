# Keep Yourself Alive — Study and interview guide

Use this guide alongside the [portfolio README](../README.md), [architecture](architecture.md), [business findings](business_findings.md), [dbt guide](../dbt/README.md), [Power BI guide](../powerbi/README.md) and [executed notebook](../ml/notebooks/01_purchase_propensity.ipynb). The aim is to explain decisions independently, not memorize code. Questions below are suggested interview practice, not actual interview questions.

## 1. Business objective and data

The project turns historical GA4 e-commerce events into reliable commercial metrics, a five-page dashboard and a simple purchase prediction model. The source is public, obfuscated Google Merchandise Store data from November 2020 through January 2021.

**Know the baseline:** 4,295,584 events; 360,129 sessions; 270,154 observed pseudonymous IDs; 4,848 purchasing sessions; 1.3462% conversion; 4,466 candidate transactions; $308,830 candidate revenue; $69.15 candidate AOV.

**Questions and answer checkpoints**

1. Tell me about the project in 60 seconds. — Explain the business problem, source, transformation architecture, outputs, one finding and a limitation.
2. Why this dataset? — Realistic event-level structure, publicly available, suitable for funnels, retention and revenue reconciliation; historical and obfuscated.
3. What is the most actionable finding? — 81.33% product-view-to-cart drop-off; investigate product detail experience, pricing and segment differences before proposing a controlled experiment.
4. Why is referral not automatically the best channel? — It leads identifiable acquisition media on conversion and candidate revenue/session, but there are no costs or causal estimates; attribution is user-level.
5. Why distinguish users from customers? — A pseudonymous identifier is not necessarily a person; multiple devices and missing observations matter.

**Exercise:** Give a one-minute overview without mentioning software names until you have explained the business problem.

## 2. Cloud and architecture

BigQuery is the analytical warehouse; SQL performs transformations. ELT means extract, load, then transform inside the warehouse. Here the public dataset was already loaded by Google, so ingestion was not implemented. Bronze/source is the existing public table; Silver normalizes events and purchase observations; Gold contains business-ready dimensions, facts and marts. The original SQL views feed Power BI; parallel dbt development views reproduce their logic and provide ML features.

6. ETL vs ELT? — Order of load and transform; ELT leverages warehouse compute.
7. Why not copy the raw source? — It is already accessible in BigQuery; duplication would add storage without initial benefit.
8. Why views? — Reusable SQL definitions without physical copies; query execution still consumes processing quota. Materialized tables may improve repeated-query performance at storage and refresh cost.
9. What is a data lake versus warehouse? — A lake typically retains varied raw files; a warehouse organizes analytical data for queries. This project uses a warehouse, not a separately implemented lake.
10. Why separate dbt schemas? — Isolate migration and avoid breaking existing Power BI connections.
11. What would change at production scale? — Incremental loading, partitioning/clustering based on usage, observability, permissions, orchestration, cost controls and deployment validation. None is claimed implemented here.

**Exercise:** Draw the two paths from GA4 to Power BI and Colab; identify where each transformation executes.

## 3. Dimensional modelling

Grain means what one row represents. A primary key identifies a row; foreign keys link it to another entity. Dimensions provide descriptive context; facts record observations or business measures. A star schema connects facts to dimensions; a fact constellation has several facts sharing conformed dimensions.

| Table | Grain |
|---|---|
| fact_events | Observed event |
| fact_sessions | Observed user-session pair |
| fact_purchases | Candidate user-transaction with usable ID |
| fact_purchase_items | Representative transaction item-array element |
| mart_daily_kpis | Calendar date |
| mart_session_funnel | Session |
| mart_customer_retention | Cohort week and activity week |
| mart_product_performance | Date and product |
| mart_acquisition_performance | Session-start date, acquisition and device |

12. Why not one giant table? — Mixed grains cause duplication, ambiguous metrics and difficult maintenance.
13. Why not use session_id alone? — It is not globally unique; combine user ID and session ID. The project found 349,545 standalone session IDs versus 360,129 user-session pairs.
14. What is a surrogate key? — A generated identifier, here deterministic hashes of composite business keys for several entities. Hashing does not itself prove uniqueness.
15. Why separate purchase and item facts? — A transaction may contain multiple items; joining raw amounts to lines multiplies transaction revenue.
16. What are conformed dimensions? — Shared consistent dimensions, e.g. date and user, used by multiple facts.
17. Why not sum daily unique users? — The same user can appear on multiple days; distinct counts are non-additive.
18. Why have marts if facts exist? — Predefined business grain and aggregation logic simplify consumption and help prevent inconsistent calculations.

**Exercise:** Sketch date, user, session and event relationships. Explain what happens when two one-to-many facts are joined at session grain without aggregation.

## 4. SQL and data quality

Review SELECT, WHERE, GROUP BY, HAVING, JOIN, CTE, window functions, arrays and UNNEST. GA4 stores parameters and items in repeated fields. Extract session identifiers from event parameters and unnest item arrays only at the intended grain. Use ROW_NUMBER with deterministic ordering for representative records, COUNTIF for conditional counts and SAFE_DIVIDE for ratios.

19. How did you handle transaction duplicates? — Group usable IDs by user and transaction; verify revenue/session/commercial payload agreement, then choose the earliest representative event with deterministic tie-break. Do not equate repeated IDs with independently verified duplicate orders.
20. Explain the revenue bridge. — Raw $362,165 = candidate $308,830 + repeated-event $21,518 + unresolved-ID $31,817.
21. What happens to missing transaction IDs? — Keep purchase observations for conversion, isolate unresolved raw revenue; do not invent orders.
22. Why is $308,751 item revenue different from $308,830 transaction revenue? — Source reconciliation differences; a $79 net gap does not prove each transaction reconciles.
23. How does the ordered funnel work? — Earliest product view, then strictly later cart, checkout and purchase in the same session. Tied timestamps do not establish sequence.
24. Why are 2,778 funnel completions fewer than 4,848 purchasing sessions? — Some purchase journeys skip stages or are incompletely observed; the strict sequence is narrower than any purchase.
25. How do you validate a warehouse? — Counts, unique/non-null keys, referential integrity, allowed values, reconciliation, grain and business invariants.
26. What is a window function? — It calculates across related rows without collapsing them; ROW_NUMBER can identify representatives.
27. LEFT JOIN vs INNER JOIN? — LEFT preserves unmatched left rows; INNER only matching rows. A right-side filter in WHERE can remove unmatched rows.

**Practice SQL (write before checking)**

A. Compute session conversion from fact_sessions:
```sql
SELECT COUNT(*) AS sessions,
       COUNTIF(has_purchase) AS converting_sessions,
       SAFE_DIVIDE(COUNTIF(has_purchase), COUNT(*)) AS conversion
FROM `keep-yourself-alive-gc.dbt_dev_gold.fact_sessions`;
```
B. Find duplicate session keys:
```sql
SELECT session_key, COUNT(*) AS n
FROM `keep-yourself-alive-gc.dbt_dev_gold.fact_sessions`
GROUP BY session_key
HAVING COUNT(*) > 1;
```
C. Independently write a query returning the top ten products by summed candidate item revenue from mart_product_performance joined to dim_products. Explain why transactions containing a product are not additive across products.
D. Write a CTE that aggregates candidate revenue by session before joining to fact_sessions. Explain why this prevents fan-out.

## 5. Business intelligence and Power BI

Power BI Desktop imports eight analytical views; the report contains Executive Overview, Conversion Funnel, Customer Retention, Product Performance, Acquisition & Devices. The published PBIX is an imported report, not a deployed public web application. A semantic model defines relationships and measures. Filter context determines the data included in a measure; row context refers to the current row in an iterator or calculated column.

28. Measure versus calculated column? — A measure evaluates under query filter context; a calculated column is evaluated row by row and stored in Import mode.
29. Why calculate ratios from sums? — A simple average of daily conversion rates weights days equally rather than sessions.
30. Explain DIVIDE. — DAX division with safe handling of zero denominator; useful for KPI ratios.
31. Why not filter executive daily KPIs by device? — The daily mart has no device grain. Use the segmented acquisition mart instead.
32. How does the funnel visual work? — A disconnected stage table supplies stage selection; SWITCH returns the corresponding measure; dimensions filter the acquisition mart.
33. What is retention here? — Return activity in a later calendar week after first observed week; not guaranteed acquisition, consecutive retention or repeat purchase.
34. Why exclude incomplete weeks from reported retention? — Right censoring reduces the opportunity to observe return activity.
35. Import vs DirectQuery? — Import stores a snapshot and requires refresh; DirectQuery queries source at interaction time subject to connector and performance constraints. The report uses Import.

**Practice DAX**
```dax
Total Sessions = SUM(mart_daily_kpis[sessions])
Converting Sessions = SUM(mart_daily_kpis[converting_sessions])
Session Conversion Rate = DIVIDE([Converting Sessions], [Total Sessions])
```
Create AOV yourself using candidate revenue and candidate transactions. Test date filtering and reconcile totals with BigQuery. Explain why 4,848 converting sessions are not the AOV denominator.

## 6. dbt and analytics engineering

dbt manages SQL transformations and their dependencies in BigQuery. It is not the database or ingestion tool. The project includes 3 staging, 7 dimension, 4 fact, 5 mart and 3 ML views: 22 total. There are 98 test definitions, with 80 warehouse and 18 ML tests reported passing in separate builds.

36. What does ref() do? — Resolves another model's relation and declares a dependency for the DAG.
37. What does source() do? — References a declared upstream source and records lineage.
38. What is materialization? — How dbt creates or represents a model: view, table, incremental, etc. All current models are views.
39. Generic versus singular tests? — Reusable parameterized checks versus custom SQL queries that return failing rows.
40. What is a DAG? — Directed acyclic graph; dependencies determine build order.
41. What is dbt build versus parse? — Build executes selected resources and tests; parse validates project structure and produces metadata without running warehouse SQL.
42. Where are credentials? — Private local profile and authorized Google credentials, never in the repository; CI uses a placeholder profile.
43. Why are fixed row-count tests appropriate here but not for live data? — This historical snapshot is fixed; a growing source needs dynamic expectations.

**Exercise:** Open dbt/models/ml/ml_purchase_propensity.sql, identify its ref dependencies and explain each join. Then inspect a generic YAML test and a singular SQL test.

## 7. Git and CI

Git records version history; GitHub hosts the repository. Staging selects changes for the next commit; commit records a local snapshot; push sends commits to a remote; pull retrieves and integrates remote changes. CI means automated validation of changes; CD refers to delivery or deployment automation.

44. Why version control SQL and notebooks? — Trace decisions, compare changes, reproduce logic and collaborate.
45. What is the difference between commit and push? — Local snapshot versus remote synchronization.
46. What does your GitHub Actions workflow actually do? — Install pinned direct dependencies, pip check, dbt parse with placeholder profile. It does not execute BigQuery data tests or deploy.
47. What happens if a test fails? — Inspect the error, reproduce locally, fix the root cause and re-run; do not hide the failure.
48. Why use a branch and pull request in a team? — Isolate changes, obtain review and run checks before merging.

**Practice:** In a disposable branch or local scratch repository, run git status, git diff, git add, git commit and git log. Explain each command. Use git pull origin main to synchronize the published project; inspect uncommitted changes first.

## 8. Predictive analytics — the published models

Read [methodology](predictive_analytics.md) and the [executed notebook](../ml/notebooks/01_purchase_propensity.ipynb) together. No tree-based algorithm is part of the published solution.

**Problem setup.** Predict whether an eligible session purchases after the first 180 seconds, within the following 24 hours and same observed session. Eligibility requires an event in seconds 150–180 and no purchase by the cutoff. Historical inputs look back 30 days. The feature dataset has 20,077 rows and 31 candidates; 11 chosen predictors become 17 transformed columns. November is warm-up; fit on 9,212 sessions, validate on 2,316, test on 8,164 January sessions; exclude 385 boundary rows.

**Preprocessing.** Standardize continuous predictors using fitting means and standard deviations; leave binary flags unchanged; encode weekday and device as dummy variables (Friday and desktop references); use 31 as missing visit-recency sentinel, not an actual observation. Fit transformations only on fitting data.

**Linear model.** y_hat = intercept + weighted predictors. Ordinary least squares minimizes squared residuals. Applied to binary y it is a linear probability model. It can predict outside [0,1]. R² = 1 - SSE/SST, where SST uses the evaluation population mean. Adjusted R² penalizes fitting-model complexity and is reported on training. Test raw R² = 0.1329; do not interpret this as a causal percentage of purchase behaviour.

**Logistic model.** p = 1/(1+exp(-z)), where z is the weighted sum. Coefficients describe log-odds; exp(coefficient) is the odds ratio conditional on other inputs. Odds = p/(1-p), not probability. Logistic regression uses log loss; L2 regularization penalizes large coefficients. Smaller C means stronger regularization; C=0.1 selected on December AP from three candidates.

| Metric | What to understand |
|---|---|
| Accuracy | Correct classifications / all observations |
| Precision | TP / (TP + FP): how many targeted sessions purchase |
| Recall | TP / (TP + FN): how many purchasing sessions are identified |
| F1 | Harmonic mean of precision and recall |
| ROC-AUC | Probability of ranking a random positive above a random negative, half credit for ties |
| Average Precision (AP) | Precision summarized over recall increments; no-skill baseline equals positive prevalence |
| Brier score | Mean squared error of probability estimates |
| Brier skill | 1 minus model Brier / fitting-prior dummy Brier |
| RMSE | Square root of MSE |
| Lift | Targeted conversion divided by population conversion |

Raw linear predictions are used for ranking and R²; clip to [0,1] for probability-error comparison. Both thresholds were selected at 0.20 on December validation F1. Choose linear by December AP, not by January outcomes.

| January result | Linear | Logistic |
|---|---:|---:|
| AP | 0.3305 | 0.3194 |
| ROC-AUC | 0.8095 | 0.8091 |
| Precision | 27.67% | 30.67% |
| Recall | 53.71% | 43.86% |
| F1 | 0.3652 | 0.3610 |
| Targeted sessions | 1,359 | 1,001 |

49. Why use a chronological split? — Simulate prediction on future observations; random splits can mix temporal regimes.
50. What is leakage? — Information unavailable at prediction time enters training or inference. Full-session duration, future events and retrospective user history can leak. Purge overlapping outcome windows and audit historical availability; do not claim perfect point-in-time guarantees.
51. Why 30 days of history? — Consistent observation opportunity; no observed history does not prove new customer.
52. Why compare linear and logistic? — Pedagogical benchmark and a model naturally suited to binary outcomes. Linear ranked better by validation AP but has invalid raw probability predictions.
53. Why not accuracy alone? — January has 91.43% non-purchasing sessions. Always predict zero and achieve 91.43% accuracy but zero recall.
54. What does lowering the threshold do? — Generally increases recall and targeting volume, may decrease precision; it does not retrain the model.
55. Explain checkout coefficient +0.266 and odds ratio 3.47. — Holding other inputs fixed, a binary checkout change adds 26.6 percentage points to the raw linear score and multiplies logistic odds by 3.47, not probability. Not causal.
56. How do you know the linear model is better? — Selected by validation AP 0.3140 versus 0.3035; January AP 0.3305 versus 0.3194 supports ranking advantage on this sample, not universal superiority.
57. What does R² 0.1329 tell you? — Raw January squared error is 13.29% below predicting the January target mean; not classification accuracy.
58. Why is Brier skill 14.79% different? — It uses clipped probability predictions and fitting-prior dummy as baseline, not the test mean.
59. Are probabilities reliable? — Both average January predictions exceed observed 8.57%; 6.08% raw linear predictions are invalid. Full calibration was not established.
60. How could you improve? — Longer data, stricter point-in-time features, nonlinear classifiers, calibration and further independent validation. No need to claim these were deployed.
61. Would discounts increase sales? — Propensity predicts observed purchases, not incremental treatment response. Run a randomized controlled experiment.

**Exercise:** Reconstruct January linear confusion matrix: TP 376, FP 983, TN 6,481, FN 324. Calculate precision, recall, F1, accuracy, coverage and lift without the notebook. Check against the published metrics. Explain the difference between the overall 1.35% conversion and eligible January 8.57% conversion.

## 9. Interview simulation and honest ownership

**Suggested 60-second introduction (adapt in your own words):**

"I built Keep Yourself Alive as an end-to-end analytics learning project using the public GA4 e-commerce dataset. I configured BigQuery, worked through SQL transformations and data validation, built a Power BI dashboard and migrated the warehouse logic into dbt. We identified a major product-view-to-cart drop-off and reconciled candidate revenue rather than treating raw purchase events as verified orders. An introductory predictive extension compares linear and logistic regression on a chronological holdout. The selected linear model identified about 54% of purchasing sessions by targeting 17% of eligible sessions in January. This is historical predictive evidence, not proof of incremental revenue. I used AI extensively for code generation and documentation, and my focus was understanding and validating the workflow."

62. Which parts did you implement independently? — Be specific about what you did yourself: project direction, cloud configuration, query execution, validation and Power BI implementation. AI supported architecture, code generation, debugging and repository management. Do not imply independent mastery.
63. Why simplify the ML scope? — The project prioritizes understanding and defensible foundational models; advanced algorithms are future study.
64. What was the hardest data-quality problem? — Explain the transaction reconciliation bridge and why purchase observations differ from candidate orders.
65. What would you recommend to a product director? — Investigate discovery and product-detail-to-cart friction; segment the analysis and test a change rather than claim causal impact.
66. What would you do differently? — Establish grain and acceptance checks early, independently implement key queries, use stronger temporal validation and more production-oriented controls.
67. Is the system production-ready? — No. Historical prototype, structural CI only, no live inference, no independently verified full combined build or complete report filter testing.

## Seven-session study plan

| Session | Focus | Deliverable from memory |
|---|---|---|
| 1 (45 min) | Business and architecture | Draw architecture; 60-second pitch |
| 2 (60 min) | Grain, facts, dimensions | Sketch relationships and explain fan-out |
| 3 (75 min) | SQL and quality | Write four queries and revenue bridge |
| 4 (45 min) | Power BI | Explain filter context; rebuild three measures |
| 5 (60 min) | dbt and Git | Explain dependencies and tests; practice commands |
| 6 (90 min) | Regression and evaluation | Explain formulas; calculate confusion metrics |
| 7 (60 min) | Mock interview | Answer 15 mixed questions aloud; revisit weak spots |

These durations are suggestions, not deadlines. Score each answer 0 (cannot explain), 1 (partial), or 2 (can explain with project example and caveat). Aim for 2 on grain, revenue, funnel, CI scope, leakage, model metrics and ownership before presenting the project. Revisit SQL and modelling using the actual repository rather than memorizing generated responses.

## Final checkpoint

Can you trace a raw event through staging, facts and marts to a dashboard KPI? Can you calculate conversion and explain the revenue bridge? Can you explain why 98 definitions do not prove a single combined build passed? Can you reproduce the simplified model's reasoning and describe its limits? If yes, the project has served its educational purpose.

The guide uses repository documentation and saved results as its project-specific basis. General definitions, example queries, suggested answers and exercises are instructional; examples were not independently executed. The repository is a learning project, not a claim of production readiness.
