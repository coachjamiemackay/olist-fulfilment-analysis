# Olist Fulfilment Network Analysis

Analysis of delivery performance and customer satisfaction across a Brazilian e-commerce fulfilment network, using SQL (BigQuery) and Tableau.

## Problem statement

The Fulfilment Network Manager needs to decide where to focus improvement efforts in the fulfilment process in order to improve customer satisfaction. Using Olist marketplace orders (Brazil, 2016–2018), this analysis will identify which regions and product categories have the most late deliveries, measure how much lateness affects review scores, and recommend 2–3 actions with their expected impact.

## Headline numbers (so far)

| Metric | Value |
|---|---|
| Delivered orders analysed | 96,470 |
| Average delivery time | 12.1 days |
| Median delivery time | 10 days |
| Late delivery rate | 6.8% |

## Tools

- **Google BigQuery** for data storage, cleaning and analysis (SQL)
- **Tableau Public** for the dashboard *(coming soon)*

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle).

Tables used: `orders`, `order_items`, `customers`, `sellers`, `products`, `reviews`, `category_translation`.

## Repository structure

```
├── README.md
├── sql/
│   ├── 01_exploration.sql
│   └── 02_build_orders_clean.sql
│   └── 03_validate_orders_clean.sql
└── docs/
    └── kpi_definitions.md   (coming soon)
```

## 1. Data exploration

- The dataset contains 99,441 orders from 2016-09-04 to 2018-10-17. Very few orders fall in the first and last months, so trend analysis covers 2017-01 to 2018-08.
- Order statuses: approved, canceled, created, delivered, invoiced, processing, shipped and unavailable. Only delivered orders (96,478) are included, because orders with other statuses have not arrived yet or never will.
- 8 delivered orders have no delivery date and are excluded, leaving 96,470 orders for analysis.
- 10% of orders (9,803) contain multiple items, and 1.3% (1,278) involve multiple sellers. Data is aggregated to one row per order before joining, so these orders are not double-counted.

## 2. Data preparation

I built a single clean table, `orders_clean`, with **one row per delivered order**:

| Column | Description |
|---|---|
| `order_id` | Unique order identifier |
| `order_purchase_timestamp` | When the customer placed the order |
| `customer_state` | Customer's Brazilian state |
| `item_count` | Number of items in the order |
| `seller_count` | Number of distinct sellers in the order |
| `total_price` | Sum of item prices |
| `total_freight` | Sum of freight costs |
| `avg_review_score` | Customer review score (averaged where an order has more than one review) |
| `delivery_days` | Calendar days from purchase to delivery |
| `is_late` | 1 if delivered after the estimated delivery date, otherwise 0 |

### Decision log

| Decision | Reason |
|---|---|
| Analyse delivered orders only | Other statuses have no completed delivery to measure |
| Exclude 8 delivered orders with no delivery date | Delivery time cannot be calculated; negligible share of orders |
| Aggregate `order_items` to one row per order before joining | Prevents multi-item orders being counted multiple times |
| Average review score for 547 orders with multiple reviews | One score per order; simple and transparent |
| Keep 646 orders with no review | Still valid for delivery KPIs; `AVG()` ignores missing scores |
| Compare calendar dates, not timestamps, for `is_late` | Estimated dates have no time component, so comparing timestamps wrongly flagged ~1,250 same-day deliveries as late (8.1% vs. 6.8%) |
| Keep very slow orders (up to 209 days) and report median alongside average | Delivery times are right-skewed; the median reflects the typical customer better |

### Validation checks

- Row count equals distinct order count (96,470), so there are no duplicates from joins.
- No missing prices; 646 missing review scores (0.7%).
- Delivery days range from 0 to 209.

## Next steps

- [ ] Define network KPIs
- [ ] Build Tableau dashboard
- [ ] Fulfilment centre placement scenario analysis
- [ ] Recommendations for the Fulfilment Network Manager
