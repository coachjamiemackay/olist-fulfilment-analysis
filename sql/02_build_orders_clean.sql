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


-- update orders_clean table to include seller location and flag orders where any seller is in a different state from the customer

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
),

seller_location AS (
  SELECT
    oi.order_id,
    MAX(CASE WHEN s.seller_state != c.customer_state THEN 1 ELSE 0 END) AS is_cross_state
  FROM `olist.order_items` AS oi
  JOIN `olist.sellers` AS s ON oi.seller_id = s.seller_id
  JOIN `olist.orders` AS o ON oi.order_id = o.order_id
  JOIN `olist.customers` AS c ON o.customer_id = c.customer_id
  GROUP BY oi.order_id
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
  sl.is_cross_state,
  TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_purchase_timestamp, DAY) AS delivery_days,
  CASE WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date) THEN 1 ELSE 0 END AS is_late
FROM `olist.orders` AS o
JOIN `olist.customers` AS c ON o.customer_id = c.customer_id
LEFT JOIN items AS i ON o.order_id = i.order_id
LEFT JOIN reviews AS r ON o.order_id = r.order_id
LEFT JOIN seller_location AS sl ON o.order_id = sl.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
