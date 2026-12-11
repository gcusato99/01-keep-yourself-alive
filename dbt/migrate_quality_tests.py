from pathlib import Path
import re

checks = {
    "06_validate_commercial_facts": {
        "product_rows": 809,
        "distinct_product_keys": 809,
        "null_product_keys": 0,
        "product_conflicts": 154,
        "transaction_rows": 4466,
        "distinct_transaction_keys": 4466,
        "represented_purchase_events": 4786,
        "unsafe_revenue_groups": 0,
        "payload_conflicts": 0,
        "candidate_revenue_usd": 308830,
        "repeated_revenue_usd": 21518,
        "expected_item_rows": 13274,
        "item_rows": 13274,
        "distinct_item_keys": 13274,
        "invalid_product_lines": 0,
        "incomplete_item_lines": 0,
        "selected_item_revenue_usd": 308751,
        "purchase_orphans": 0,
        "item_orphans": 0,
        "unresolved_id_events": 906,
        "unresolved_revenue_usd": 31817,
        "reconstructed_raw_revenue_usd": 362165
    },

    "07_validate_daily_kpis": {
        "calendar_days": 92,
        "distinct_dates": 92,
        "null_dates": 0,
        "total_events": 4295584,
        "purchase_events": 5692,
        "total_sessions": 360129,
        "converting_sessions": 4848,
        "session_conversion_pct": 1.3462,
        "avg_observed_duration_seconds": 203.33,
        "candidate_transactions": 4466,
        "candidate_revenue_usd": 308830,
        "candidate_aov_usd": 69.15,
        "unresolved_id_events": 906,
        "unresolved_raw_revenue_usd": 31817,
        "period_active_users": 270154
    },

    "08_validate_session_funnel": {
        "total_sessions": 360129,
        "distinct_session_keys": 360129,
        "null_session_keys": 0,
        "product_view_sessions": 77020,
        "cart_sessions": 14380,
        "checkout_sessions": 5187,
        "ordered_purchase_sessions": 2778,
        "any_purchase_sessions": 4848,
        "purchases_outside_ordered_funnel": 2070,
        "invalid_sequences": 0
    },

    "09_validate_customer_retention": {
        "cohort_week_rows": 105,
        "distinct_cohort_week_keys": 105,
        "cohorts": 14,
        "enrolled_users": 270154,
        "expected_enrolled_users": 270154,
        "partial_week_rows": 14,
        "invalid_enrollment_rows": 0,
        "invalid_population_rows": 0,
        "invalid_partial_rates": 0,
        "invalid_complete_rates": 0
    },

    "10_validate_performance_marts": {
        "product_day_rows": 8753,
        "distinct_product_day_keys": 8753,
        "sold_products": 789,
        "item_lines": 13274,
        "units_sold": 19530,
        "item_revenue_usd": 308751,
        "product_orphans": 0,
        "acquisition_segment_rows": 18765,
        "distinct_acquisition_keys": 18765,
        "sessions": 360129,
        "converting_sessions": 4848,
        "product_view_sessions": 77020,
        "cart_sessions": 14380,
        "checkout_sessions": 5187,
        "ordered_purchase_sessions": 2778,
        "candidate_transactions": 4466,
        "candidate_revenue_usd": 308830,
        "acquisition_orphans": 0,
        "invalid_funnel_segments": 0
    }
}

for filename, expected in checks.items():

    source = Path("../sql/quality") / f"{filename}.sql"

    sql = source.read_text(encoding="utf-8")

    sql = re.sub(
        r"\b(?:silver|gold)\.(\w+)",
        lambda match: "{{ ref('" + match.group(1) + "') }}",
        sql
    )

    sql = sql.strip().removesuffix(";")

    conditions = "\n    OR ".join(
        f"{column} IS DISTINCT FROM {value}"
        for column, value in expected.items()
    )

    test = (
        f"WITH validation AS (\n{sql}\n)\n"
        f"SELECT *\n"
        f"FROM validation\n"
        f"WHERE {conditions}\n"
    )

    name = filename.split("_", 1)[1]
    destination = Path("tests") / f"assert_{name}.sql"

    destination.write_text(test, encoding="utf-8")

    print(f"Created test: {destination.name}")