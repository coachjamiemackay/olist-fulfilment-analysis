-- overall network KPIs

SELECT
  ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
  APPROX_QUANTILES(delivery_days, 2)[OFFSET(1)] AS median_delivery_days,
  ROUND(AVG(avg_review_score), 2) AS avg_review_score,
  ROUND(
    AVG(CASE WHEN is_late = 0 THEN avg_review_score END)
    - AVG(CASE WHEN is_late = 1 THEN avg_review_score END)
  , 2) AS review_gap_on_time_vs_late,
  ROUND(100 * SUM(total_freight) / SUM(total_price), 2) AS freight_pct_of_order_value,
  ROUND(100 * AVG(CASE WHEN seller_count > 1 THEN 1 ELSE 0 END), 2) AS multi_seller_rate_pct,
  ROUND(100 * AVG(is_cross_state), 2) AS cross_state_rate_pct
FROM `olist.orders_clean`;

--- KPIs by state

SELECT
  customer_state,
  COUNT(*) AS orders,
  ROUND(100 * AVG(is_late), 2) AS late_rate_pct,
  ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
  APPROX_QUANTILES(delivery_days, 2)[OFFSET(1)] AS median_delivery_days,
  ROUND(AVG(avg_review_score), 2) AS avg_review_score,
  ROUND(
    AVG(CASE WHEN is_late = 0 THEN avg_review_score END)
    - AVG(CASE WHEN is_late = 1 THEN avg_review_score END)
  , 2) AS review_gap_on_time_vs_late,
  ROUND(100 * SUM(total_freight) / SUM(total_price), 2) AS freight_pct_of_order_value,
  ROUND(100 * AVG(CASE WHEN seller_count > 1 THEN 1 ELSE 0 END), 2) AS multi_seller_rate_pct,
  ROUND(100 * AVG(is_cross_state), 2) AS cross_state_rate_pct,
  SUM(is_late) AS late_orders
FROM `olist.orders_clean`
GROUP BY customer_state
HAVING COUNT(*) >= 300
ORDER BY late_rate_pct DESC;
