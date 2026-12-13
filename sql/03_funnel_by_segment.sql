-- 03_funnel_by_segment.sql
-- Purpose: where is the funnel weakest? Same session-level (open) funnel,
-- split by device, new vs returning, acquisition medium, and top countries.
-- Save result as: data/funnel_by_segment.csv

WITH events AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id,
    event_name,
    device.category      AS device,
    traffic_source.medium AS medium,   -- user's first-touch medium
    geo.country          AS country
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
sessions AS (
  SELECT
    user_pseudo_id,
    session_id,
    ANY_VALUE(device)  AS device,
    ANY_VALUE(medium)  AS medium,
    ANY_VALUE(country) AS country,
    IF(MAX(IF(event_name = 'first_visit', 1, 0)) = 1, 'new', 'returning') AS user_type,
    MAX(IF(event_name = 'view_item', 1, 0))      AS view_item,
    MAX(IF(event_name = 'add_to_cart', 1, 0))    AS add_to_cart,
    MAX(IF(event_name = 'begin_checkout', 1, 0)) AS begin_checkout,
    MAX(IF(event_name = 'purchase', 1, 0))       AS purchase
  FROM events
  WHERE session_id IS NOT NULL
  GROUP BY user_pseudo_id, session_id
),
top_countries AS (
  SELECT country FROM sessions GROUP BY country ORDER BY COUNT(*) DESC LIMIT 8
),
long AS (
  SELECT 'device' AS segment_type, IFNULL(device, '(null)') AS segment_value, * EXCEPT (device, medium, country, user_type) FROM sessions
  UNION ALL
  SELECT 'user_type', user_type, * EXCEPT (device, medium, country, user_type) FROM sessions
  UNION ALL
  SELECT 'medium', IFNULL(medium, '(null)'), * EXCEPT (device, medium, country, user_type) FROM sessions
  UNION ALL
  SELECT 'country', IFNULL(country, '(null)'), * EXCEPT (device, medium, country, user_type)
  FROM sessions WHERE country IN (SELECT country FROM top_countries)
)
SELECT
  segment_type,
  segment_value,
  COUNT(*)            AS sessions,
  SUM(view_item)      AS view_item,
  SUM(add_to_cart)    AS add_to_cart,
  SUM(begin_checkout) AS begin_checkout,
  SUM(purchase)       AS purchase
FROM long
GROUP BY segment_type, segment_value
ORDER BY segment_type, sessions DESC;
