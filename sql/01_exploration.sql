-- overview of data: total orders and date range

SELECT
  COUNT(order_id) AS total_orders,
  MIN(order_purchase_timestamp) AS earliest_order,
  MAX(order_purchase_timestamp) AS latest_order
FROM `olist.orders`;


-- orders per month: find months with too few orders for trend analysis

SELECT
  DATE_TRUNC(DATE(order_purchase_timestamp), MONTH) AS order_month,
  COUNT(*) AS orders
FROM `olist.orders`
GROUP BY order_month
ORDER BY order_month;


-- order status and number of orders in each

SELECT
 order_status,
 COUNT(order_status) AS order_status_count
FROM `olist.orders`
GROUP BY order_status
ORDER BY order_status_count DESC;


-- delivered orders missing a delivery date

SELECT
 COUNT(*) AS missing_delivery_date
FROM `olist.orders`
WHERE order_status = 'delivered' AND
  order_delivered_customer_date IS NULL;


-- orders with multiple items

SELECT
  order_id,
  COUNT(*) AS item_count
FROM `olist.order_items`
GROUP BY order_id
HAVING COUNT(*) > 1;


-- orders with multiple sellers

SELECT
  order_id,
  COUNT(DISTINCT seller_id) AS seller_count
FROM `olist.order_items`
GROUP BY order_id
HAVING COUNT(DISTINCT seller_id) > 1;


-- orders with multiple reviews

SELECT
  order_id,
  COUNT(*) AS review_count
FROM `olist.reviews`
GROUP BY order_id
HAVING COUNT(*) > 1;
