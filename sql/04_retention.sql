-- 04_retention.sql
-- Purpose: weekly retention of NEW users (cohort = week of their first_visit).
-- Using first_visit avoids counting existing customers as "new" in week 1.
-- Save result as: data/retention.csv

WITH activity AS (
  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), WEEK) AS week
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
cohorts AS (
  SELECT
    user_pseudo_id,
    MIN(DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), WEEK)) AS cohort_week
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'first_visit'
  GROUP BY user_pseudo_id
)
SELECT
  c.cohort_week,
  DATE_DIFF(a.week, c.cohort_week, WEEK) AS week_n,
  COUNT(DISTINCT a.user_pseudo_id)        AS active_users
FROM cohorts AS c
JOIN activity AS a USING (user_pseudo_id)
WHERE a.week >= c.cohort_week
GROUP BY c.cohort_week, week_n
ORDER BY c.cohort_week, week_n;
