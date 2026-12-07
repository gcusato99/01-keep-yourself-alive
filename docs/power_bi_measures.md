# Executive Power BI measures (draft)

Create each expression separately in mart_daily_kpis in the Power BI Service semantic model. The project owner has created the semantic model with eight imported views; the model screenshot shows all six intended relationships, including the bidirectional one-to-one date/daily KPI relationship. Exact relationship columns, date types and DAX results remain to be verified in the service.

```dax
Total Sessions = SUM(mart_daily_kpis[sessions])
Converting Sessions = SUM(mart_daily_kpis[converting_sessions])
Session Conversion Rate = DIVIDE([Converting Sessions], [Total Sessions])
Candidate Transactions = SUM(mart_daily_kpis[candidate_transactions])
Candidate Revenue = SUM(mart_daily_kpis[candidate_revenue_usd])
Average Order Value = DIVIDE([Candidate Revenue], [Candidate Transactions])
Total Events = SUM(mart_daily_kpis[total_events])
Average Session Duration = DIVIDE(SUM(mart_daily_kpis[total_observed_duration_seconds]), [Total Sessions])
Events per Session = DIVIDE([Total Events], [Total Sessions])
Unresolved Revenue = SUM(mart_daily_kpis[unresolved_raw_revenue_usd])
```

Create one measure at a time; the above is a reference listing, not a single executable DAX expression. Format counts as whole numbers, conversion as percentage (four decimals for validation, two for reporting), USD values as currency with two decimals, duration as seconds and events/session as decimal.

Full-window expected values: 360,129 sessions; 4,848 converting sessions; 1.3462% conversion; 4,466 candidate transactions; USD 308,830 candidate revenue; USD 69.15 candidate AOV; 4,295,584 events; 203.33 seconds average observed duration; 11.93 events/session; USD 31,817 unresolved raw revenue. Test date slicing against the SQL daily mart. Device and acquisition filters do not apply to these daily executive measures; use separate segmented measures for those pages. Daily distinct users cannot be summed; exact period distinct active-user measure deferred until a user-grain serving view is imported. AOV uses candidate transactions, not any-purchase sessions. Measures are not yet confirmed created or tested.

## First report validation

Owner screenshot of the Power BI Service table confirms all ten measures exist. Nine displayed values match the full-window SQL baselines: 360129 sessions, 4848 converting sessions, 4295584 events, 11.93 events/session, 4466 candidate transactions, USD 308830 candidate revenue, USD 69.15 AOV, 203.33 seconds observed duration and USD 31817 unresolved revenue. Conversion displays 0.01 as a rounded decimal; change measure format to percentage (two decimal places) and confirm 1.35% before marking that check complete. Expected raw ratio 4848/360129 = 0.01346184284. Currency formatting should explicitly identify USD. Date slicer and filter behavior remain untested. Note that Events per Session as currently defined divides event-date counts by session-start-date counts; it is an exact full-window average but may differ from mean events of sessions starting in a filtered date range. Label accordingly or use a session-grain numerator for the latter metric. Executive overview layout: date slicer, five main cards (sessions, conversion, candidate transactions, candidate revenue, candidate AOV), daily revenue, sessions and conversion trends, secondary duration and unresolved-revenue context. Exact period distinct active users remains deferred.
