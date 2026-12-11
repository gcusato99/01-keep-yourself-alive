# Power BI report

The five-page Keep Yourself Alive report was built in Power BI Desktop using Import mode and the eight Gold analytical views listed in the [model documentation](../docs/power_bi_measures.md).

## Deliverables

- [Report theme](Keep_Yourself_Alive_Theme.json): reusable Power BI theme.
- [Power BI report (PBIX)](Keep_Yourself_Alive.pbix?raw=true): published binary, verified present on main on 2026-12-11.

## Report structure

All five pages use a 1600 × 900 canvas and page navigation.

| Page | Report objects | Analytical focus |
|---|---:|---|
| Executive Overview | 16 | Daily commercial and traffic KPIs |
| Conversion Funnel | 16 | Ordered journey and stage drop-off |
| Customer Retention | 11 | Weekly first-observed user cohorts |
| Product Performance | 15 | Product revenue, volume and concentration |
| Acquisition & Devices | 17 | Segmented traffic and commercial performance |

Object counts include navigation, text boxes, slicers, cards and charts. The supplied PBIX passed ZIP integrity checks and includes an embedded DataModel and report definitions; it was not executed in Power BI during this inspection.

## Reproduction

To view the existing imported report, download the PBIX and open it in Power BI Desktop. Refresh requires authorized access or repointing the queries.

1. Deploy the BigQuery views in dependency order using the SQL scripts in this repository.
2. Connect Power BI Desktop to the Gold views using your own Google account and project configuration.
3. Import the report theme and use the model and measure documentation as a reference.
4. Reconcile results against the BigQuery validation queries before publishing.

The report uses historical obfuscated public GA4 sample data. Review imported data, connection metadata and access requirements before distributing any PBIX file. Refresh requires access to the configured BigQuery project or repointing the queries to a reproduced warehouse.

## Validation scope

Full-window headline metrics and selected breakdowns were checked against the SQL baselines using report screenshots. The project owner confirmed the conversion page's functionality. Publication is verified. Report execution and complete filter-test evidence have not been independently verified here. See [business findings](../docs/business_findings.md) for interpretation and limitations.
