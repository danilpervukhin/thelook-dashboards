-- TheLook E-commerce Performance dashboard
-- Looker Studio custom-query data source (one row per order item)
-- Source: bigquery-public-data.thelook_ecommerce
-- No tables are created, so nothing expires in the BigQuery sandbox.
-- Personal columns (names, emails, street addresses) are left out on purpose.

WITH items AS (
SELECT
  -- keys
  oi.id                                   AS order_item_id,
  oi.order_id,
  oi.user_id,
  oi.product_id,

  -- order
  oi.status,
  DATE(oi.created_at)                     AS order_date,
  oi.sale_price,
  p.cost                                  AS product_cost,
  oi.sale_price - p.cost                  AS gross_profit,

  -- KPI flags (revenue = Complete + Shipped; Returned tracked separately)
  oi.status IN ('Complete', 'Shipped')    AS is_revenue,
  oi.status = 'Returned'                  AS is_returned,

  -- customer order sequence (1 = first order) for new vs repeat analysis
  DENSE_RANK() OVER (
    PARTITION BY oi.user_id
    ORDER BY o.created_at, o.order_id
  )                                       AS customer_order_number,

  -- product
  p.category,
  p.department,
  p.brand,
  p.name                                  AS product_name,

  -- customer
  u.country,
  u.state,
  u.traffic_source,
  u.gender,
  u.age,
  CASE
    WHEN u.age < 18 THEN 'Under 18'
    WHEN u.age < 25 THEN '18-24'
    WHEN u.age < 35 THEN '25-34'
    WHEN u.age < 45 THEN '35-44'
    WHEN u.age < 55 THEN '45-54'
    ELSE '55+'
  END                                     AS age_group,
  DATE(u.created_at)                      AS customer_signup_date

FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
JOIN `bigquery-public-data.thelook_ecommerce.orders`      AS o ON oi.order_id   = o.order_id
JOIN `bigquery-public-data.thelook_ecommerce.products`    AS p ON oi.product_id = p.id
JOIN `bigquery-public-data.thelook_ecommerce.users`       AS u ON oi.user_id    = u.id

-- TheLook's generator writes some orders with future timestamps; keep only orders up to today
WHERE oi.created_at <= CURRENT_TIMESTAMP()
)

SELECT
  items.*,

  -- KPI helper columns so Looker Studio formulas stay simple
  IF(is_revenue, sale_price, 0)                        AS revenue,
  IF(is_revenue, gross_profit, 0)                      AS revenue_gross_profit,
  IF(is_revenue, order_id, NULL)                       AS revenue_order_id,
  IF(is_returned, 1, 0)                                AS returned_items,
  IF(is_revenue OR is_returned, 1, 0)                  AS returnable_items,
  IF(customer_order_number = 1, user_id, NULL)         AS new_customer_id,
  IF(MAX(customer_order_number) OVER (PARTITION BY user_id) >= 2,
     user_id, NULL)                                    AS repeat_customer_id
FROM items
