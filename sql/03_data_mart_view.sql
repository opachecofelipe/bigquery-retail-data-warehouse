


-- Data mart
CREATE OR REPLACE VIEW `YOUR_PROJECT_ID.retail_dm.vw_sales_summary` AS
SELECT
  fs.order_line_id,
  fs.order_id,
  fs.order_number,
  fs.order_datetime,
  fs.order_status,
  fs.currency,

  dd.full_date,
  dd.year,
  dd.month_number,
  dd.month_name,
  dd.quarter,
  dd.is_weekend,

  dc.customer_id,
  dc.first_name,
  dc.last_name,
  dc.email,

  ds.store_id,
  ds.store_code,
  ds.store_name,
  ds.city AS store_city,
  ds.country AS store_country,

  dp.product_id,
  dp.sku,
  dp.product_name,
  dp.brand,
  dp.category_id,
  dp.category_name,

  dch.channel_name,

  dpay.payment_method,

  fs.quantity,
  fs.unit_price,
  fs.discount_amount,
  fs.tax_amount,
  fs.sales_amount

FROM `YOUR_PROJECT_ID.retail_dw.fact_sales` fs

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_date` dd
  ON fs.date_key = dd.date_key

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_customer` dc
  ON fs.customer_key = dc.customer_key

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_store` ds
  ON fs.store_key = ds.store_key

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_product` dp
  ON fs.product_key = dp.product_key

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_channel` dch
  ON fs.channel_key = dch.channel_key

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_payment` dpay
  ON fs.payment_key = dpay.payment_key;



SELECT *
FROM `YOUR_PROJECT_ID.retail_dm.vw_sales_summary`
LIMIT 20;


SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT order_line_id) AS distinct_order_lines,
  COUNT(DISTINCT order_id) AS distinct_orders,
  ROUND(SUM(sales_amount), 2) AS total_revenue
