# KPI Definitions

Key performance indicators for the Olist fulfilment network, calculated from the `orders_clean` table (one row per delivered order).

| KPI | Definition | Formula | Why it matters |
|---|---|---|---|
| **Average delivery days** | The average number of calendar days from purchase to delivery to the customer, for delivered orders. | Sum of (delivery date − purchase date) ÷ number of delivered orders | Higher average delivery days mean customers wait longer for orders, which can mean lower satisfaction and fewer repeat orders. Comparing it across regions or categories highlights where the fulfilment network is slow. |
| **Median delivery days** | The middle value when all delivery times are sorted from shortest to longest. | Median of (delivery date − purchase date) | Shows how long a typical customer waits without being affected by a few extreme delays. A large gap between median and average signals a problem with very slow orders. |
| **Average review score** | Average customer review score (1–5) across delivered orders with a review. | Sum of order review scores ÷ number of orders with a review | Shows on average how satisfied customers were with their orders. |
| **Average review score for late vs. on-time orders** | Difference in average review score between on-time and late orders. | Average review score of on-time orders − average review score of late orders | Highlights how much late delivery affects customer satisfaction. |
| **Freight cost as % of order value** | Total freight cost as a percentage of total product value, for delivered orders. | Sum of freight cost ÷ sum of order value × 100 | If delivery is expensive in a certain region, it suggests stock should be held closer to the customer. |
| **Multi-seller order rate** | % of delivered orders containing items from more than one seller. | Orders with more than one seller ÷ total delivered orders × 100 | Orders with multiple sellers mean more shipping costs and more opportunity for late delivery, which can lower review scores. Products that are often bought together can be placed in the same location to reduce these split shipments. |
| **Cross-state shipment rate** | % of delivered orders where at least one seller is in a different state from the customer. | Orders with at least one seller in a different state from the customer ÷ total delivered orders × 100 | If cross-state orders are slower and cost more, it suggests stock should be held closer to demand. |
