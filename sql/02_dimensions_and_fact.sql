
CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_category` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY category_id) AS category_key,
  category_id,
  category_name,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg.category`;


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_category`
ORDER BY category_key;


SELECT
  COUNT(*) AS total_categories,
  COUNT(DISTINCT category_id) AS distinct_category_ids,
  COUNT(DISTINCT category_key) AS distinct_category_keys
FROM `YOUR_PROJECT_ID.retail_dw.dim_category`;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_product` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY p.product_id) AS product_key,
  p.product_id,
  p.sku,
  p.product_name,
  p.brand,
  p.category_id,
  c.category_key,
  c.category_name,
  p.current_list_price,
  p.ingestion_ts,
  p.source_system,
  p.batch_id
FROM `YOUR_PROJECT_ID.retail_stg.product` p
LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_category` c
  ON p.category_id = c.category_id;


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_product`
ORDER BY product_key;


SELECT
  COUNT(*) AS total_products,
  COUNT(DISTINCT product_id) AS distinct_product_ids,
  COUNT(DISTINCT product_key) AS distinct_product_keys,
  COUNTIF(category_key IS NULL) AS products_without_category_key
FROM `YOUR_PROJECT_ID.retail_dw.dim_product`;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_store` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY store_id) AS store_key,
  store_id,
  store_code,
  store_name,
  city,
  country,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg.store`;


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_store`
ORDER BY store_key;


SELECT
  COUNT(*) AS total_stores,
  COUNT(DISTINCT store_id) AS distinct_store_ids,
  COUNT(DISTINCT store_key) AS distinct_store_keys
FROM `YOUR_PROJECT_ID.retail_dw.dim_store`;


SELECT
  column_name,
  data_type
FROM `YOUR_PROJECT_ID.retail_stg.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'customer'
ORDER BY ordinal_position;


SELECT
  column_name,
  data_type
FROM `YOUR_PROJECT_ID.retail_stg_raw.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'tmp_customer'
ORDER BY ordinal_position;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_customer` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY customer_id) AS customer_key,
  customer_id,
  email,
  first_name,
  last_name,
  phone,
  created_at,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg.customer`;


SELECT
  COUNT(*) AS total_customers,
  COUNT(DISTINCT customer_id) AS distinct_customer_ids,
  COUNT(DISTINCT customer_key) AS distinct_customer_keys
FROM `YOUR_PROJECT_ID.retail_dw.dim_customer`;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_payment` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY payment_method) AS payment_key,
  payment_method
FROM (
  SELECT DISTINCT payment_method
  FROM `YOUR_PROJECT_ID.retail_stg.payment`
  WHERE payment_method IS NOT NULL
);


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_payment`
ORDER BY payment_key;


SELECT
  COUNT(*) AS total_payment_methods,
  COUNT(DISTINCT payment_method) AS distinct_payment_methods,
  COUNT(DISTINCT payment_key) AS distinct_payment_keys
FROM `YOUR_PROJECT_ID.retail_dw.dim_payment`;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_channel` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY channel) AS channel_key,
  channel AS channel_name
FROM (
  SELECT DISTINCT channel
  FROM `YOUR_PROJECT_ID.retail_stg.sales_order`
  WHERE channel IS NOT NULL
);


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_channel`
ORDER BY channel_key;


SELECT
  COUNT(*) AS total_channels,
  COUNT(DISTINCT channel_name) AS distinct_channel_names,
  COUNT(DISTINCT channel_key) AS distinct_channel_keys
FROM `YOUR_PROJECT_ID.retail_dw.dim_channel`;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_date` AS
SELECT
  CAST(FORMAT_DATE('%Y%m%d', date_value) AS INT64) AS date_key,
  date_value AS full_date,
  EXTRACT(DAY FROM date_value) AS day,
  EXTRACT(DAYOFWEEK FROM date_value) AS day_of_week_number,
  FORMAT_DATE('%A', date_value) AS day_name,
  EXTRACT(WEEK FROM date_value) AS week_of_year,
  EXTRACT(MONTH FROM date_value) AS month_number,
  FORMAT_DATE('%B', date_value) AS month_name,
  EXTRACT(QUARTER FROM date_value) AS quarter,
  EXTRACT(YEAR FROM date_value) AS year,
  CASE
    WHEN EXTRACT(DAYOFWEEK FROM date_value) IN (1, 7) THEN TRUE
    ELSE FALSE
  END AS is_weekend
FROM UNNEST(
  GENERATE_DATE_ARRAY('2023-01-01', '2025-12-31', INTERVAL 1 DAY)
) AS date_value;


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_date`
ORDER BY full_date
LIMIT 20;


SELECT
  COUNT(*) AS total_dates,
  MIN(full_date) AS first_date,
  MAX(full_date) AS last_date
FROM `YOUR_PROJECT_ID.retail_dw.dim_date`;


# FACT SALES
CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.fact_sales` AS
SELECT
  sol.order_line_id,
  so.order_id,
  so.order_number,

  dd.date_key,
  dc.customer_key,
  ds.store_key,
  dp.product_key,
  dch.channel_key,
  dpay.payment_key,

  so.customer_id,
  so.store_id,
  sol.product_id,

  sol.quantity,
  sol.unit_price,
  sol.discount_amount,
  sol.tax_amount,
  sol.sales_amount,

  so.order_datetime,
  so.order_status,
  so.currency,

  CURRENT_TIMESTAMP() AS fact_load_ts

FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line` sol

LEFT JOIN `YOUR_PROJECT_ID.retail_stg.sales_order` so
  ON sol.order_id = so.order_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_date` dd
  ON DATE(so.order_datetime) = dd.full_date

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_customer` dc
  ON so.customer_id = dc.customer_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_store` ds
  ON so.store_id = ds.store_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_product` dp
  ON sol.product_id = dp.product_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_channel` dch
  ON so.channel = dch.channel_name

LEFT JOIN `YOUR_PROJECT_ID.retail_stg.payment` pay
  ON so.order_id = pay.order_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_payment` dpay
  ON pay.payment_method = dpay.payment_method

WHERE so.order_id IS NOT NULL;


SELECT
  COUNT(*) AS total_fact_rows,
  COUNT(DISTINCT order_line_id) AS distinct_order_line_ids,
  COUNT(DISTINCT order_id) AS distinct_orders
FROM `YOUR_PROJECT_ID.retail_dw.fact_sales`;


SELECT
  COUNTIF(date_key IS NULL) AS missing_date_key,
  COUNTIF(customer_key IS NULL) AS missing_customer_key,
  COUNTIF(store_key IS NULL) AS missing_store_key,
  COUNTIF(product_key IS NULL) AS missing_product_key,
  COUNTIF(channel_key IS NULL) AS missing_channel_key,
  COUNTIF(payment_key IS NULL) AS missing_payment_key
FROM `YOUR_PROJECT_ID.retail_dw.fact_sales`;


SELECT
  ROUND(SUM(sales_amount), 2) AS total_revenue,
  COUNT(DISTINCT order_id) AS total_orders,
  ROUND(SUM(sales_amount) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM `YOUR_PROJECT_ID.retail_dw.fact_sales`;



SELECT
  so.store_id,
  COUNT(*) AS order_lines_affected
FROM `YOUR_PROJECT_ID.retail_dw.fact_sales` fs
LEFT JOIN `YOUR_PROJECT_ID.retail_stg.sales_order` so
  ON fs.order_id = so.order_id
WHERE fs.store_key IS NULL
GROUP BY so.store_id
ORDER BY order_lines_affected DESC;


SELECT *
FROM `YOUR_PROJECT_ID.retail_dw.dim_store`
ORDER BY store_id;


SELECT
  store_id,
  channel,
  COUNT(*) AS orders_count
FROM `YOUR_PROJECT_ID.retail_stg.sales_order`
GROUP BY store_id, channel
ORDER BY store_id, channel;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.dim_store` AS
SELECT
  ROW_NUMBER() OVER (ORDER BY store_id) AS store_key,
  store_id,
  store_code,
  store_name,
  city,
  country,
  ingestion_ts,
  source_system,
  batch_id
FROM (
  SELECT
    0 AS store_id,
    'ONLINE' AS store_code,
    'Online Store' AS store_name,
    'Online' AS city,
    'Ireland' AS country,
    CURRENT_TIMESTAMP() AS ingestion_ts,
    'derived_dimension_record' AS source_system,
    '20260311_batch1' AS batch_id

  UNION ALL

  SELECT
    store_id,
    store_code,
    store_name,
    city,
    country,
    ingestion_ts,
    source_system,
    batch_id
  FROM `YOUR_PROJECT_ID.retail_stg.store`
);


# RECRIANDO FACT_SALES CORRIGINDO STORE_ID = 0
CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_dw.fact_sales` AS
SELECT
  sol.order_line_id,
  so.order_id,
  so.order_number,

  dd.date_key,
  dc.customer_key,
  ds.store_key,
  dp.product_key,
  dch.channel_key,
  dpay.payment_key,

  so.customer_id,
  so.store_id,
  sol.product_id,

  sol.quantity,
  sol.unit_price,
  sol.discount_amount,
  sol.tax_amount,
  sol.sales_amount,

  so.order_datetime,
  so.order_status,
  so.currency,

  CURRENT_TIMESTAMP() AS fact_load_ts

FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line` sol

LEFT JOIN `YOUR_PROJECT_ID.retail_stg.sales_order` so
  ON sol.order_id = so.order_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_date` dd
  ON DATE(so.order_datetime) = dd.full_date

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_customer` dc
  ON so.customer_id = dc.customer_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_store` ds
  ON so.store_id = ds.store_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_product` dp
  ON sol.product_id = dp.product_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_channel` dch
  ON so.channel = dch.channel_name

LEFT JOIN `YOUR_PROJECT_ID.retail_stg.payment` pay
  ON so.order_id = pay.order_id

LEFT JOIN `YOUR_PROJECT_ID.retail_dw.dim_payment` dpay
  ON pay.payment_method = dpay.payment_method

WHERE so.order_id IS NOT NULL;



SELECT
  COUNTIF(date_key IS NULL) AS missing_date_key,
  COUNTIF(customer_key IS NULL) AS missing_customer_key,
  COUNTIF(store_key IS NULL) AS missing_store_key,
  COUNTIF(product_key IS NULL) AS missing_product_key,
  COUNTIF(channel_key IS NULL) AS missing_channel_key,
  COUNTIF(payment_key IS NULL) AS missing_payment_key
FROM `YOUR_PROJECT_ID.retail_dw.fact_sales`;
