-- 02_funnel.sql
-- Purpose: session-level purchase funnel for the whole period.
--   "open"   = sessions that fired the step at all
--   "closed" = sessions that fired the step AND every earlier step
-- A big gap between open and closed counts is a data-quality finding worth noting.
-- Save result as: data/funnel.csv

WITH events AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id,
    event_name
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
sessions AS (
  SELECT
    user_pseudo_id,
    session_id,
    MAX(IF(event_name = 'view_item', 1, 0))         AS s1_view_item,
    MAX(IF(event_name = 'add_to_cart', 1, 0))       AS s2_add_to_cart,
    MAX(IF(event_name = 'begin_checkout', 1, 0))    AS s3_begin_checkout,
    MAX(IF(event_name = 'add_shipping_info', 1, 0)) AS s4_add_shipping_info,
    MAX(IF(event_name = 'add_payment_info', 1, 0))  AS s5_add_payment_info,
    MAX(IF(event_name = 'purchase', 1, 0))          AS s6_purchase
  FROM events
  WHERE session_id IS NOT NULL
  GROUP BY user_pseudo_id, session_id
)
SELECT
  COUNT(*) AS sessions,
  -- open funnel
  SUM(s1_view_item)         AS open_view_item,
  SUM(s2_add_to_cart)       AS open_add_to_cart,
  SUM(s3_begin_checkout)    AS open_begin_checkout,
  SUM(s4_add_shipping_info) AS open_add_shipping_info,
  SUM(s5_add_payment_info)  AS open_add_payment_info,
  SUM(s6_purchase)          AS open_purchase,
  -- closed funnel
  SUM(s1_view_item)                                                                  AS closed_view_item,
  SUM(s1_view_item * s2_add_to_cart)                                                 AS closed_add_to_cart,
  SUM(s1_view_item * s2_add_to_cart * s3_begin_checkout)                             AS closed_begin_checkout,
  SUM(s1_view_item * s2_add_to_cart * s3_begin_checkout * s4_add_shipping_info)      AS closed_add_shipping_info,
  SUM(s1_view_item * s2_add_to_cart * s3_begin_checkout * s4_add_shipping_info
      * s5_add_payment_info)                                                         AS closed_add_payment_info,
  SUM(s1_view_item * s2_add_to_cart * s3_begin_checkout * s4_add_shipping_info
      * s5_add_payment_info * s6_purchase)                                           AS closed_purchase
FROM sessions;
