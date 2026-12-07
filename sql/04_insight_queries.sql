-- Five revenue-insight queries on the data mart view retail_dm.vw_sales_summary.
-- Replace the dataset prefix with your own project if needed.

-- Insight 1: Monthly revenue trend
SELECT year, month_number, month_name,
       ROUND(SUM(sales_amount), 2) AS monthly_revenue,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales_amount) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM retail_dm.vw_sales_summary
GROUP BY year, month_number, month_name
ORDER BY year, month_number;

-- Insight 2: Channel performance (online vs in-store)
SELECT channel_name,
       ROUND(SUM(sales_amount), 2) AS total_revenue,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales_amount) / COUNT(DISTINCT order_id), 2) AS average_order_value,
       ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2) AS average_items_per_order,
       ROUND(SUM(sales_amount) * 100 / SUM(SUM(sales_amount)) OVER (), 2) AS revenue_share_percentage
FROM retail_dm.vw_sales_summary
GROUP BY channel_name
ORDER BY total_revenue DESC;

-- Insight 3: Category concentration
SELECT category_name,
       ROUND(SUM(sales_amount), 2) AS total_revenue,
       SUM(quantity) AS total_units_sold,
       ROUND(SUM(sales_amount) * 100 / SUM(SUM(sales_amount)) OVER (), 2) AS revenue_share_percentage
FROM retail_dm.vw_sales_summary
GROUP BY category_name
ORDER BY total_revenue DESC;

-- Insight 4: Customer value segmentation (NTILE into three tiers)
WITH customer_revenue AS (
  SELECT customer_id,
         ROUND(SUM(sales_amount), 2) AS total_revenue,
         COUNT(DISTINCT order_id) AS total_orders,
         ROUND(SUM(sales_amount) / COUNT(DISTINCT order_id), 2) AS average_order_value
  FROM retail_dm.vw_sales_summary
  GROUP BY customer_id
), ranked AS (
  SELECT *, NTILE(3) OVER (ORDER BY total_revenue DESC) AS value_tier
  FROM customer_revenue
)
SELECT customer_id, total_revenue, total_orders, average_order_value,
       CASE WHEN value_tier = 1 THEN 'HIGH_VALUE'
            WHEN value_tier = 2 THEN 'MEDIUM_VALUE'
            ELSE 'LOW_VALUE' END AS customer_segment
FROM ranked
ORDER BY total_revenue DESC;

-- Insight 5: Store benchmarking
SELECT store_name, store_city, channel_name,
       ROUND(SUM(sales_amount), 2) AS total_revenue,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales_amount) / COUNT(DISTINCT order_id), 2) AS average_order_value,
       SUM(quantity) AS total_units_sold
FROM retail_dm.vw_sales_summary
GROUP BY store_name, store_city, channel_name
ORDER BY total_revenue DESC;
