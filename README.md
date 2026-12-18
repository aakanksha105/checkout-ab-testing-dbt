# Checkout A/B Test | Snowflake + dbt

**Business question.** Does a simplified checkout increase the share of assigned visitors who purchase within seven days?

[Decision summary](analysis/decision.md) · [Experiment SQL](models/experiment_inference.sql) · [Visitor model](models/experiment_visitors.sql)

## Experiment design

- **Control and treatment.** Existing checkout vs. a simulated simplified flow, with independent 50/50 assignment at the visitor level.
- **Primary metric.** Share of all assigned visitors with at least one purchase during the seven days starting on their assignment date. Visitors without orders stay in the denominator. Results are evaluated after the full follow-up window.
- **Decision rule.** At the fixed readout, check the 50/50 allocation with a chi-square test. Evaluate the conversion lift with a two-sided pooled two-proportion z test at α = 0.05 and report an unpooled 95% confidence interval. Review revenue per visitor as a descriptive secondary metric.
- **Data.** The committed seeds contain 16,000 simulated visitors and their orders. Treatment lift is built into the data generator. Purchases on day 8 exercise the attribution cutoff. Each date represents a calendar day.

## dbt workflow

`assignments + orders → experiment_visitors → experiment_summary → experiment_inference`

Tests check visitor and order key uniqueness, valid variants, order ownership, positive order values, and minimum counts for the normal approximation. `scripts/report.py` converts the dbt statistics into a decision memo using Python's standard normal tail calculation.

## Run locally

From the project root, using Python 3.11 or 3.12:

```bash
python -m venv .venv
source .venv/bin/activate
pip install 'dbt-duckdb>=1.9,<2'
dbt build --profiles-dir . --target local
python scripts/report.py
```

Run `python scripts/generate.py` to recreate the seeds using the fixed random seed.

## Run on Snowflake

Install `dbt-snowflake>=1.9,<2` in a virtual environment. Set `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_ROLE`, `SNOWFLAKE_WAREHOUSE`, and `SNOWFLAKE_DATABASE`. Optionally set `SNOWFLAKE_SCHEMA` (default `CHECKOUT_AB`). Use a role authorized to use the warehouse and create the project tables and schema as needed. The profile uses browser-based authentication.

```bash
dbt debug --profiles-dir . --target snowflake
dbt build --profiles-dir . --target snowflake
dbt show --profiles-dir . --target snowflake --select experiment_inference
```

The decision memo comes from the local run. Snowflake execution requires your Snowflake account.

## Portfolio bullet

Built a dbt project with Snowflake configuration to evaluate a simulated checkout A/B test across 16,000 visitors using seven-day conversion, a two-proportion significance test, and a sample-ratio check.

## Checkout star schema

The fact_checkout table stores one row per assigned visitor, including shoppers who placed no order. Its measures are seven-day conversion (0 or 1) and revenue in USD. Natural keys join to dim_device, dim_variant and dim_date (assignment date). These dimensions describe the simulated experiment only.

Run `dbt build --profiles-dir . --target local` from this directory. The local DuckDB build covers two seeds, seven models and 22 tests. The star_reconciliation test joins the dimensions back to the fact table and checks that all original visitor records are reproduced. The Snowflake profile is optional and has not been tested with this extension.

Example conversion breakdown:

```sql
select v.variant_name, d.device_name, t.calendar_month,
       count(*) as shoppers, avg(f.converted) as conversion_rate
from fact_checkout f
join dim_variant v using (variant_key)
join dim_device d using (device_key)
join dim_date t using (date_key)
group by v.variant_name, d.device_name, t.calendar_month;
```
