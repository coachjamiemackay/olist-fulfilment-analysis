-- check orders_clean table: duplicates, cross state delivery rate, delivery days (min, max, avg, median) and late rate

SELECT
  COUNT(*) AS row_count,
  COUNT(DISTINCT order_id) AS order_count,
  COUNTIF(is_cross_state IS NULL) AS null_cross_state,
  ROUND(100 * AVG(is_cross_state), 2) AS cross_state_rate_pct,
  MIN(delivery_days) AS min_delivery_days,
  MAX(delivery_days) AS max_delivery_days,
  ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
  APPROX_QUANTILES(delivery_days, 2)[OFFSET(1)] AS median_delivery_days,
  ROUND(100 * AVG(is_late), 2) AS late_rate_pct
FROM `olist.orders_clean`;

-- Check missing values in reviews and price

SELECT
  COUNTIF(avg_review_score is NULL) AS null_review,
  COUNTIF(total_price is NULL) AS null_price
FROM `olist.orders_clean`;


-- 20 slowest orders

SELECT *
FROM `olist.orders_clean`
ORDER BY delivery_days DESC LIMIT 20;


-- late rate: timestamps vs dates

SELECT
  ROUND(100 * AVG(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END), 2) AS late_rate_timestamp,
  ROUND(100 * AVG(CASE WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date) THEN 1 ELSE 0 END), 2) AS late_rate_date
FROM `olist.orders`
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
