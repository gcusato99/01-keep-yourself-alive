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

## Executive overview checkpoint and funnel page draft

Owner screenshot confirms conversion displays 1.35% and weighted observed duration displays 203.33 seconds. The five report pages exist, with executive cards and four daily trend charts. Numeric display units, card labels, explicit Total Events measure, date slicer tests, unresolved-revenue card and early-November revenue investigation remain open. The next page uses mart_acquisition_performance, not mart_daily_kpis, to support device and acquisition filtering.

Create this disconnected calculated table using New table:

```dax
Funnel Stages =
DATATABLE(
    "Stage", STRING,
    "Stage Order", INTEGER,
    {
        {"0 | All sessions", 0},
        {"1 | Product view", 1},
        {"2 | Add to cart", 2},
        {"3 | Begin checkout", 3},
        {"4 | Purchase", 4}
    }
)
```

Create these measures separately in mart_acquisition_performance:

```dax
Funnel Sessions =
SWITCH(
    SELECTEDVALUE('Funnel Stages'[Stage Order]),
    0, SUM(mart_acquisition_performance[sessions]),
    1, SUM(mart_acquisition_performance[product_view_sessions]),
    2, SUM(mart_acquisition_performance[cart_sessions]),
    3, SUM(mart_acquisition_performance[checkout_sessions]),
    4, SUM(mart_acquisition_performance[ordered_purchase_sessions])
)

Segment Session Conversion =
DIVIDE(SUM(mart_acquisition_performance[converting_sessions]), SUM(mart_acquisition_performance[sessions]))

Segment Ordered Conversion =
DIVIDE(SUM(mart_acquisition_performance[ordered_purchase_sessions]), SUM(mart_acquisition_performance[sessions]))
```

Funnel chart category Stage, values Funnel Sessions. Sort stages ascending if available; alternatively descending count preserves monotonic stage order except possible ties. Use date, device_type and acquisition_medium slicers from dimensions. Stage table remains disconnected; SELECTEDVALUE supplies the stage context while slicers filter acquisition mart normally. Expected full-window stage values 360129, 77020, 14380, 5187, 2778; overall conversion 1.35%, ordered conversion 0.77%. These measures and visuals remain untested. Do not use executive daily measures under device or acquisition slicers.
