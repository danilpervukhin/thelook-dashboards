# TheLook E-commerce Performance Dashboards

An interactive 3-page sales dashboard built in **Looker Studio** on top of **Google BigQuery**, using the public [TheLook e-commerce dataset](https://console.cloud.google.com/marketplace/product/bigquery-public-data/thelook-ecommerce). A Tableau version built on the same data is coming next.

**🔗 Live report:** [TheLook E-commerce Performance (Looker Studio)](https://lookerstudio.google.com/reporting/41d2ccfd-8900-4c65-a500-7d6b7938a765)

![Executive Overview](screenshots/01-executive-overview.png)

---

## What the dashboard answers

| Page | Business question | What's on it |
|---|---|---|
| **Executive Overview** | How is the business doing, and is it improving? | Revenue, Orders, Avg Order Value, Gross Margin %, Return Rate (each vs. the previous period); monthly revenue & orders trend; top 10 categories by revenue; revenue by country map |
| **Customers & Acquisition** | Who is buying, and where do they come from? | Customers, New Customers, Avg Order Value, Repeat Customer Rate; monthly customers vs. new customers; customers by traffic source; customers by country |
| **Products & Returns** | Which products make money, and which come back? | Gross Profit, Gross Margin %, Return Rate; monthly revenue vs. return rate; top 10 categories by return rate; category profitability & returns table |

All pages share report-level filters: **date range** (default: last 365 days), **country**, **traffic source** and **product category**. KPI cards compare against the previous period of the same length.

<p>
  <img src="screenshots/02-customers-acquisition.png" width="49%" alt="Customers & Acquisition page">
  <img src="screenshots/03-products-returns.png" width="49%" alt="Products & Returns page">
</p>

---

## Key findings

Last 12 months (Dec 4, 2025 – Dec 4, 2026), checked against BigQuery:

1. **Revenue nearly doubled.** $2.38M in revenue from 27.8K orders, **up 95%** from $1.22M in the previous 12 months. Monthly revenue grew from $119K (Dec 2025) to $328K (Nov 2026). December 2026 is a partial month, so the last point on the trend drops.
2. **Margin held steady while volume grew.** Gross margin stayed at **51.9%** ($1.23M gross profit). The two largest categories differ: Outerwear & Coats (12.5% of revenue) earns a 55.4% margin, while Jeans (11.5% of revenue) earns only 46.4%.
3. **Search drives acquisition.** About **70%** of customers came from Search and 15% from Organic. Facebook, Email and Display together bring in only ~15%.
4. **Revenue is concentrated in three countries.** China (34%), the United States (23%) and Brazil (14%) generate **~70% of revenue**.
5. **Returns are a broad, steady cost.** **15.4%** of sold items are returned. Category return rates fall between 13% and 20%, so returns aren't caused by one problem category. The highest rates are in small categories (Clothing Sets 20%, Leggings 18%, Maternity 17%).
6. **Most buyers are new, but nearly half come back.** 27.3K of 38.1K customers in the period placed their first order, and **47%** of customers have ordered more than once.

> TheLook is a **synthetic** dataset that Google regenerates continuously, so the live report's numbers move a little every day. The figures above are a snapshot as of December 2026.

---

## How it's built

```
bigquery-public-data.thelook_ecommerce
  order_items ─┬─ orders
               ├─ products
               └─ users
        │
        ▼
Looker Studio custom query  (looker-studio/sql/thelook_order_items.sql)
  one row per order item + KPI helper columns
        │
        ▼
Calculated fields  (kpi-definitions.md)
        │
        ▼
3-page report: filters ▸ KPI cards ▸ trend ▸ breakdowns
```

- **One custom query, no saved tables.** The project runs in the **BigQuery sandbox** (no billing), where saved tables and views expire after 60 days. Instead, the report's data source is a custom SQL query against the public dataset, so it never expires.
- **KPI logic lives in SQL.** The query adds helper columns (`revenue`, `revenue_order_id`, `returned_items`, `new_customer_id`, `repeat_customer_id`, …) so each Looker Studio metric is a simple `SUM` or `COUNT_DISTINCT` and stays correct under any filter.
- **Window functions** rank each customer's orders (`DENSE_RANK`) to tell new customers from repeat customers.
- **Privacy by design.** Names, emails and street addresses are left out of the data source.
- **Data freshness:** 12-hour cache. Future-dated rows from the generator are filtered out (`created_at <= CURRENT_TIMESTAMP()`).

Metric definitions and formulas are in **[kpi-definitions.md](kpi-definitions.md)**. Build and design notes are in **[looker-studio/README.md](looker-studio/README.md)**.

---

## Repository structure

```
thelook-dashboards/
├── README.md
├── kpi-definitions.md          # revenue rule + every calculated field
├── looker-studio/
│   ├── README.md               # data source setup, report layout, design system
│   └── sql/
│       └── thelook_order_items.sql
├── screenshots/                # full-resolution page captures
├── tableau/                    # Tableau version (in progress)
└── LICENSE
```

## Tools

Google BigQuery (SQL) · Looker Studio · TheLook e-commerce public dataset

## Related project

[thelook-ecommerce-sql-analysis](https://github.com/danilpervukhin/thelook-ecommerce-sql-analysis): an exploratory SQL analysis of the same dataset in BigQuery.

---

*Built by [Danil Pervukhin](https://github.com/danilpervukhin), MS Analytics student (Georgia Tech OMSA).*
