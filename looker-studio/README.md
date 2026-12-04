# Looker Studio build notes

How the report is set up, so it can be rebuilt from scratch.

## 1. Data source

1. In Looker Studio: **Create → Data source → BigQuery → Custom query**.
2. Choose your billing project. The BigQuery sandbox (free, no billing account) works.
3. Paste [`sql/thelook_order_items.sql`](sql/thelook_order_items.sql) with **Use Legacy SQL** off.
4. Settings used:
   - Credentials: owner's credentials, so viewers don't need BigQuery access
   - Data freshness: 12 hours
   - `country` field type: **Geo › Country**
5. Add the calculated fields listed in [`../kpi-definitions.md`](../kpi-definitions.md).

**Why a custom query instead of a saved table?** In the BigQuery sandbox, tables and views expire after 60 days and scheduled queries aren't available. A custom query reads the public dataset live, so the report keeps working with no maintenance.

## 2. Report layout

Canvas 1360 × 1000 px. The built-in page navigation is hidden and replaced by custom sidebar buttons.

| Area | Position (x, y, w, h) | Scope |
|---|---|---|
| Navy sidebar + "TheLook / ANALYTICS" brand | 16, 16, 150, 968 | Report-level |
| Page nav buttons (Overview / Customers / Products) | 28, 150 / 206 / 262 · 126 × 48 | Per page (active state differs) |
| Page title | 186, 14 | Per page |
| Date range control | 1064, 22, 280, 44 | Report-level |
| Filter bar (country, traffic_source, category) | 186, 84, 1158, 54 | Report-level |
| KPI cards with icon tiles | y = 156, h = 104 | Per page |
| Trend chart | 186, 276, 1158, 320 | Per page |
| Two breakdown charts | 186 / 773, 616, 571, 368 | Per page |

Report-level controls apply to all three pages, so a filter chosen on one page carries over to the others.

## 3. Design system

The style is modelled on a common "sidebar + card" Looker Studio template layout.

| Token | Value |
|---|---|
| Page background | `#EEF1F5` |
| Sidebar / inactive nav button | `#104378` (text `#B9CCE3`) |
| Active nav button | `#2F6FB0` (text white) |
| Filter bar | `#DCE3EB` |
| Cards | white, 12 px radius |
| KPI icon tiles | `#8EC0F2`, white glyphs |
| Chart palette | `#3D8BE0` `#A9CFF5` `#104378` `#6FB1F0` `#C9DFF6` `#2F6FB0` |
| Font | Montserrat |

## 4. Validation

Before the report was published, every KPI card was checked against the same metric computed directly in BigQuery for the same date window. Revenue, orders, AOV, margin, return rate, customers, new customers and repeat rate all matched.
