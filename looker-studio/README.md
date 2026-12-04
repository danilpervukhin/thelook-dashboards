# Looker Studio build notes

How the report's data source is set up, so it can be rebuilt from scratch.

## Data source

1. In Looker Studio: **Create → Data source → BigQuery → Custom query**.
2. Choose your billing project. The BigQuery sandbox (free, no billing account) works.
3. Paste [`sql/thelook_order_items.sql`](sql/thelook_order_items.sql) with **Use Legacy SQL** off.
4. Settings used:
   - Credentials: owner's credentials, so viewers don't need BigQuery access
   - Data freshness: 12 hours
   - `country` field type: **Geo › Country**
5. Add the calculated fields listed in [`../kpi-definitions.md`](../kpi-definitions.md).

**Why a custom query instead of a saved table?** In the BigQuery sandbox, tables and views expire after 60 days and scheduled queries aren't available. A custom query reads the public dataset live, so the report keeps working with no maintenance.

## Report design

Three pages with a navy sidebar for navigation, a shared filter bar (date range, country, traffic source, category) and white KPI cards above the charts. Filters are report-level, so a selection carries across pages. Font: Montserrat, with a blue palette (#104378 / #3D8BE0).

## Validation

Before the report was published, every KPI card was checked against the same metric computed directly in BigQuery for the same date window. Revenue, orders, AOV, margin, return rate, customers, new customers and repeat rate all matched.
