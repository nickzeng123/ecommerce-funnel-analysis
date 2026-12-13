# E-commerce Funnel Diagnosis & Experiment Design

Where does an online store's purchase funnel lose customers, who is hit hardest, and what A/B test should the team run to fix it?

**Data:** Google Analytics 4 event export for the Google Merchandise Store, a public BigQuery dataset (`bigquery-public-data.ga4_obfuscated_sample_ecommerce`): about 4.3M events and 360K sessions, Nov 1 2020 – Jan 31 2021.

**Tools:** SQL (BigQuery), Python (pandas, statsmodels, SciPy, seaborn)

## Key findings

1. **The biggest leak is product page → cart.** 80% of sessions that view a product never add it to cart. Every later funnel step keeps at least 39% of sessions.
2. **New visitors convert 4.5× lower than returning visitors** (0.67% vs. 3.03% of sessions) and make up 71% of all sessions. The gap is significant after Benjamini–Hochberg correction. Device and country show no significant difference.
3. **Holiday shoppers rarely return.** December new-user cohorts come back in week 1 about half as often as November cohorts.
4. **Shopping spans multiple sessions.** 46% of checkouts follow a cart built in an earlier session, so a session-level funnel undercounts conversion. `begin_checkout` and `add_shipping_info` also fire together, so the real funnel has 5 steps, not 6.
5. **Revenue tracking breaks from Jan 26:** purchases continue at normal levels, but recorded revenue drops to near zero. Those days are excluded from average order value.

## Recommendation

Run an A/B test that shows shipping cost and estimated delivery date on product pages for new visitors.
- **Primary metric:** add-to-cart rate among new users who view a product
- **Guardrails:** purchase rate, revenue per session, average order value
- **Design:** randomize by user; a power analysis shows about 7,900 users per arm (about 5 weeks) to detect a 10% relative lift on a 17.0% baseline; run outside the late-November to mid-January holiday window
- **Value:** up to about $3,800 per month in extra revenue if the lift carries through to purchases (an upper bound)

## Repository

```
sql/
  01_data_check.sql         event volumes, date range, missing session ids
  02_funnel.sql             session-level purchase funnel (open vs. closed)
  03_funnel_by_segment.sql  funnel by device, new/returning, traffic source, country
  04_retention.sql          weekly retention of new-user cohorts
  05_daily_metrics.sql      daily users, sessions, purchases, revenue
data/                       query results (CSV)
analysis.ipynb              analysis, charts, significance tests, power analysis
```

## Reproduce

1. Run each query in `sql/` in BigQuery (the free sandbox is enough) and save the results to `data/` under the file name given at the top of each query.
2. Run `analysis.ipynb` top to bottom.

## Limitations

Obfuscated sample data covering one holiday-heavy quarter; the new-vs-returning gap partly reflects purchase intent rather than site quality; traffic source is first-touch only; a user-level funnel is the natural next step.
