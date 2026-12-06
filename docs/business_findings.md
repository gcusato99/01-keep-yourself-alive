# Initial business findings

Observation window: November 1, 2020–January 31, 2021. Source: public obfuscated GA4 e-commerce sample. Results are descriptive, not causal or independently verified sales.

## Executive baseline

| KPI | Value |
|---|---:|
| Observed distinct user IDs | 270154 |
| Sessions | 360129 |
| Events | 4295584 |
| Any-purchase sessions | 4848 |
| Any-purchase session conversion | 1.3462% |
| Candidate transactions | 4466 |
| Candidate revenue USD | 308830 |
| Candidate AOV USD | 69.15 |
| Candidate item revenue USD | 308751 |
| Units | 19530 |

Unresolved-ID raw revenue USD 31,817 is separate. Repeated-event revenue USD 21,518 is excluded under the consolidation policy. Net item-to-transaction revenue difference USD 79 is retained. Observed duration averages 203.33 seconds and is not active engagement time.

## Ordered funnel

All sessions 360,129; product view 77,020 (21.3868%); cart 14,380 (18.6705% of views); checkout 5,187 (36.0709% of carts); purchase 2,778 (53.557% of checkouts). Ordered completion 0.7714% of all sessions; 2,070 any-purchase sessions fall outside this strict sequence. Largest absolute loss: 283,109 sessions before product view; largest proportional loss: 81.3295% at view-to-cart. These suggest hypotheses, not causes; alternative journeys and tied timestamps can affect the funnel.

## Retention

Pooled complete-week return rates: Week 1 4.2676% (10,600 of 248,382 eligible IDs), Week 2 1.9073%, Week 4 1.1997%, Week 12 0.4084% (82 of 20,078, one cohort). First-observed cohorts are not necessarily new customers; return is any observed activity, not repeat purchase or consecutive weekly activity. Changing eligible cohorts and right censoring limit comparisons.

## Products

789 products have eligible consolidated item lines out of 809 observed usable product IDs. 13,274 lines, 19,530 units, USD 308,751 item revenue. 20 dimension products are absent from this consolidated population. Top ten account for USD 34,923 (11.31%); leading product accounts for about 1.60%. No product cost or margin data.

| ID | Product | Category | Units | Transactions containing product | Item revenue USD |
|---|---|---|---:|---:|---:|
| 9195292 | Google Canteen Bottle Black | Drinkware | 250 | 130 | 4930 |
| 9195140 | Google Utility BackPack | Bags | 48 | 47 | 4752 |
| 9195130 | Google Zip Hoodie F/C | Apparel | 80 | 75 | 4020 |
| 9194259 | Google Campus Bike | Accessories | 116 | 97 | 3840 |
| 9197759 | Google Incognito Techpack V2 | Bags | 47 | 36 | 3563 |
| 9199130 | Super G Unisex Joggers | Shop by Brand | 100 | 93 | 3072 |
| 9196652 | Google Heathered Pom Beanie | New | 231 | 171 | 2844 |
| 9195032 | Google Camp Mug Ivory | Drinkware | 259 | 189 | 2756 |
| 9184916 | Google Crewneck Sweatshirt Navy | Uncategorized Items | 57 | 53 | 2618 |
| 9196606 | Google Badge Heavyweight Pullover Black | Apparel | 52 | 47 | 2528 |

## Devices

| Device | Sessions | Converting sessions | Conversion % | View-to-cart % | Checkout completion % | Candidate revenue USD |
|---|---:|---:|---:|---:|---:|---:|
| desktop | 208942 | 2749 | 1.3157 | 18.5256 | 52.6723 | 178950 |
| mobile | 143185 | 1995 | 1.3933 | 18.9272 | 54.7358 | 124582 |
| tablet | 8002 | 104 | 1.2997 | 17.8824 | 54.9550 | 5298 |

Mobile is 0.0776 percentage points above desktop (about 5.9% relative); this small observed difference does not establish a causal or statistically reliable advantage. Repeated sessions by users complicate independent-session inference.

## User acquisition medium

| Medium | Sessions | Converting sessions | Conversion % | View-to-cart % | Candidate revenue USD | Revenue/session USD |
|---|---:|---:|---:|---:|---:|---:|
| organic | 122841 | 1347 | 1.0965 | 17.4398 | 90673 | 0.74 |
| (none) | 83459 | 1079 | 1.2929 | 18.8766 | 68346 | 0.82 |
| referral | 63524 | 1056 | 1.6624 | 19.5955 | 71186 | 1.12 |
| <Other> | 52058 | 506 | 0.9720 | 17.8109 | 30470 | 0.59 |
| (data deleted) | 22629 | 707 | 3.1243 | 23.8749 | 40349 | 1.78 |
| cpc | 15618 | 153 | 0.9796 | 16.8245 | 7806 | 0.50 |

Organic leads volume and total candidate revenue. Referral leads identifiable media on conversion and candidate revenue/session. CPC has low observed revenue/session but cost data are missing, so profitability and ROAS cannot be inferred. Retain deleted/other labels as unknown or ambiguous, not actionable channels. Acquisition is user-level attribution, not session-specific attribution.

## Suggested next investigations

Compare discovery and view-to-cart by device and acquisition segments; assess uncertainty and user clustering; examine category concentration and channel composition. Any experiments or intervention recommendations need additional evidence.

Reproduction: [daily KPIs](../sql/quality/07_validate_daily_kpis.sql), [funnel](../sql/quality/08_validate_session_funnel.sql), [retention](../sql/analysis/01_weekly_retention.sql), [top products](../sql/analysis/02_top_products.sql), [device performance](../sql/analysis/03_device_performance.sql), [acquisition performance](../sql/analysis/04_acquisition_performance.sql).
