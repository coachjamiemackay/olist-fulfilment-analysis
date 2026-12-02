-- create orders_clean table 

CREATE OR REPLACE TABLE `olist.orders_clean` AS

WITH items AS (
  SELECT
    order_id,
    COUNT(order_id) AS item_count,
    COUNT(DISTINCT seller_id) AS seller_count,
    SUM(price) AS total_price,
    SUM(freight_value) AS total_freight
  FROM `olist.order_items`
  GROUP BY order_id
  ),

reviews AS (
  SELECT
    order_id,
    AVG(review_score) AS avg_review_score
  FROM `olist.reviews`
  GROUP BY order_id
)

SELECT
  o.order_id,
  o.order_purchase_timestamp,
  c.customer_state,
  i.item_count,
  i.seller_count,
  i.total_price,
  i.total_freight,
  r.avg_review_score,
  TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_purchase_timestamp, DAY) AS delivery_days,
  CASE WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date) THEN 1 ELSE 0 END AS is_late
FROM `olist.orders` AS o
JOIN `olist.customers` AS c ON o.customer_id = c.customer_id
LEFT JOIN items AS i ON o.order_id = i.order_id
LEFT JOIN reviews AS r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- check orders_clean table 

SELECT
  COUNT(*) AS row_count,
  COUNT(DISTINCT order_id) AS order_count,
  MIN(delivery_days) AS min_delivery_days,
  MAX(delivery_days) AS max_delivery_days,
  ROUND(AVG(delivery_days),1) AS avg_delivery_days,
  APPROX_QUANTILES(delivery_days, 2)[OFFSET(1)] AS median_delivery_days,
  ROUND(100*AVG(is_late),2) AS late_rate_percentage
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
