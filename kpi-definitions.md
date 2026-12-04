# KPI Definitions

Every metric in the report is a Looker Studio calculated field built on helper columns from the data-source query ([`looker-studio/sql/thelook_order_items.sql`](looker-studio/sql/thelook_order_items.sql)). The grain is **one row per order item**.

## Business rules

| Rule | Definition |
|---|---|
| **Revenue** | `sale_price` of order items with status **Complete** or **Shipped**. Processing, Cancelled and Returned items are not revenue. |
| **Returns** | Items with status **Returned**. They are tracked separately, not netted out of revenue. |
| **Returnable items** | Items that reached the customer: Complete, Shipped or Returned. This is the denominator for Return Rate. |
| **Gross profit** | `sale_price − product cost` on revenue items. |
| **New customer** | A customer whose **first-ever** order falls inside the selected date range. |
| **Repeat customer** | A customer with **2 or more orders** across their history. |
| **Date** | `order_date` = order item creation date. The report defaults to the last 365 days and compares against the previous 365. |

## Helper columns (created in SQL)

| Column | Logic |
|---|---|
| `revenue` | `IF(status IN ('Complete','Shipped'), sale_price, 0)` |
| `revenue_gross_profit` | `IF(is_revenue, sale_price - cost, 0)` |
| `revenue_order_id` | `IF(is_revenue, order_id, NULL)` |
| `returned_items` | `IF(status = 'Returned', 1, 0)` |
| `returnable_items` | `IF(is_revenue OR is_returned, 1, 0)` |
| `customer_order_number` | `DENSE_RANK() OVER (PARTITION BY user_id ORDER BY order created_at, order_id)` |
| `new_customer_id` | `IF(customer_order_number = 1, user_id, NULL)` |
| `repeat_customer_id` | `IF(MAX(customer_order_number) OVER (PARTITION BY user_id) >= 2, user_id, NULL)` |

## Calculated fields (Looker Studio)

| Metric | Formula | Format | Used on |
|---|---|---|---|
| Total Revenue | `SUM(revenue)` | USD | Overview, Products |
| Orders | `COUNT_DISTINCT(revenue_order_id)` | Number | Overview |
| Avg Order Value | `SUM(revenue) / COUNT_DISTINCT(revenue_order_id)` | USD | Overview, Customers |
| Gross Profit | `SUM(revenue_gross_profit)` | USD | Products |
| Gross Margin % | `SUM(revenue_gross_profit) / SUM(revenue)` | Percent | Overview, Products |
| Returned Items | `SUM(returned_items)` | Number | Available for ad-hoc analysis |
| Return Rate | `SUM(returned_items) / SUM(returnable_items)` | Percent | Overview, Products |
| Customers | `COUNT_DISTINCT(user_id)` | Number | Customers |
| New Customers | `COUNT_DISTINCT(new_customer_id)` | Number | Customers |
| Repeat Customer Rate | `COUNT_DISTINCT(repeat_customer_id) / COUNT_DISTINCT(user_id)` | Percent | Customers |

## Design notes

- **Ratios are computed from sums, not averaged.** For example, Gross Margin % is `SUM(profit) / SUM(revenue)`, so it stays correct when the data is filtered or broken down by any dimension.
- **Distinct counts use helper IDs.** `revenue_order_id` is NULL for non-revenue items, so `COUNT_DISTINCT` counts only orders that produced revenue. Cancelled or returned items don't inflate Orders or AOV.
- **Return Rate's change colors are reversed.** On the KPI cards a drop in Return Rate shows green and a rise shows red, because lower is better.
- **`country` is typed as Geo › Country** so the map charts work.
