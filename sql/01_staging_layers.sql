
CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_category` AS
SELECT
  category_id,
  category_name,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'manual_seed' AS source_system,
  'batch_001' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.Category`;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_category`
LIMIT 20;

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.category` AS
SELECT
  category_id,
  TRIM(category_name) AS category_name,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_category`
WHERE category_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY category_id
  ORDER BY ingestion_ts DESC
) = 1;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg.category`
ORDER BY category_id;

SELECT
  COUNT(*) AS total_categories,
  COUNT(DISTINCT category_id) AS distinct_category_ids
FROM `YOUR_PROJECT_ID.retail_stg.category`;

SELECT
  table_name
FROM `YOUR_PROJECT_ID.retail_stg_raw.INFORMATION_SCHEMA.TABLES`
ORDER BY table_name;

SELECT
  table_name
FROM `YOUR_PROJECT_ID.retail_stg.INFORMATION_SCHEMA.TABLES`
ORDER BY table_name;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_product`
LIMIT 20;

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_product` AS
SELECT
  product_id,
  category_id,
  sku,
  product_name,
  brand,
  current_list_price,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'csv_upload' AS source_system,
  'batch_001' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_product`;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_product`
ORDER BY product_id;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.product` AS
SELECT
  product_id,
  category_id,
  UPPER(TRIM(sku)) AS sku,
  TRIM(product_name) AS product_name,
  TRIM(brand) AS brand,
  current_list_price,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_product`
WHERE product_id IS NOT NULL
  AND category_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY product_id
  ORDER BY ingestion_ts DESC
) = 1;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg.product`
ORDER BY product_id;

SELECT
  COUNT(*) AS total_products,
  COUNT(DISTINCT product_id) AS distinct_product_ids
FROM `YOUR_PROJECT_ID.retail_stg.product`;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_customer` AS
SELECT
  customer_id,
  email,
  first_name,
  last_name,
  phone,
  created_at,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'csv_upload' AS source_system,
  'batch_001' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_customer`;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_customer`
ORDER BY customer_id
LIMIT 20;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.customer` AS
SELECT
  customer_id,
  LOWER(TRIM(email)) AS email,
  TRIM(first_name) AS first_name,
  TRIM(last_name) AS last_name,
  TRIM(CAST(phone AS STRING)) AS phone,
  created_at,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_customer`
WHERE customer_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY customer_id
  ORDER BY ingestion_ts DESC
) = 1;


SELECT
  COUNT(*) AS total_customers,
  COUNT(DISTINCT customer_id) AS distinct_customer_ids
FROM `YOUR_PROJECT_ID.retail_stg.customer`;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg.customer`
ORDER BY customer_id
LIMIT 20;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_store`
LIMIT 20;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_store` AS
SELECT
  CAST(store_id AS INT64) AS store_id,
  UPPER(TRIM(store_code)) AS store_code,
  TRIM(store_name) AS store_name,
  TRIM(city) AS city,
  TRIM(country) AS country,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'mysql_retail_oltp' AS source_system,
  '20260311_batch1' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_store`
WHERE store_id IS NOT NULL;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_store`
ORDER BY store_id;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.store` AS
SELECT
  store_id,
  UPPER(TRIM(store_code)) AS store_code,
  TRIM(store_name) AS store_name,
  TRIM(city) AS city,
  TRIM(country) AS country,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_store`
WHERE store_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY store_id
  ORDER BY ingestion_ts DESC
) = 1;


SELECT
  COUNT(*) AS total_stores,
  COUNT(DISTINCT store_id) AS distinct_store_ids
FROM `YOUR_PROJECT_ID.retail_stg.store`;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg.store`
ORDER BY store_id;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_employee`
LIMIT 20;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_employee` AS
SELECT
  CAST(employee_id AS INT64) AS employee_id,
  UPPER(TRIM(employee_code)) AS employee_code,
  TRIM(first_name) AS first_name,
  TRIM(last_name) AS last_name,
  TRIM(role) AS role,
  CAST(store_id AS INT64) AS store_id,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'mysql_retail_oltp' AS source_system,
  '20260311_batch1' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_employee`
WHERE employee_id IS NOT NULL;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_employee`
ORDER BY employee_id;

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.employee` AS
SELECT
  employee_id,
  store_id,
  UPPER(TRIM(employee_code)) AS employee_code,
  TRIM(first_name) AS first_name,
  TRIM(last_name) AS last_name,
  TRIM(role) AS role,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_employee`
WHERE employee_id IS NOT NULL
  AND store_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY employee_id
  ORDER BY ingestion_ts DESC
) = 1;

SELECT
  COUNT(*) AS total_employees,
  COUNT(DISTINCT employee_id) AS distinct_employee_ids
FROM `YOUR_PROJECT_ID.retail_stg.employee`;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_sales_order`
LIMIT 20;


SELECT
  column_name,
  data_type
FROM `YOUR_PROJECT_ID.retail_stg_raw.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'tmp_sales_order'
ORDER BY ordinal_position;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_sales_order` AS
SELECT
  CAST(order_id AS INT64) AS order_id,
  TRIM(order_number) AS order_number,
  CAST(customer_id AS INT64) AS customer_id,
  CAST(store_id AS INT64) AS store_id,
  CAST(employee_id AS INT64) AS employee_id,
  order_datetime,
  UPPER(TRIM(channel)) AS channel,
  UPPER(TRIM(order_status)) AS order_status,
  UPPER(TRIM(currency)) AS currency,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'mysql_retail_oltp' AS source_system,
  '20260311_batch1' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_sales_order`
WHERE order_id IS NOT NULL;

SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_sales_order`
ORDER BY order_id
LIMIT 20;

CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.sales_order` AS
SELECT
  order_id,
  TRIM(order_number) AS order_number,
  customer_id,
  store_id,
  employee_id,
  order_datetime,
  UPPER(TRIM(channel)) AS channel,
  UPPER(TRIM(order_status)) AS order_status,
  UPPER(TRIM(currency)) AS currency,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_sales_order`
WHERE order_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY order_id
  ORDER BY ingestion_ts DESC
) = 1;

SELECT
  COUNT(*) AS total_orders,
  COUNT(DISTINCT order_id) AS distinct_order_ids
FROM `YOUR_PROJECT_ID.retail_stg.sales_order`;

SELECT DISTINCT channel
FROM `YOUR_PROJECT_ID.retail_stg.sales_order`
ORDER BY channel;

SELECT DISTINCT order_status
FROM `YOUR_PROJECT_ID.retail_stg.sales_order`
ORDER BY order_status;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_sales_order_line`
LIMIT 20;


SELECT
  column_name,
  data_type
FROM `YOUR_PROJECT_ID.retail_stg_raw.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'tmp_sales_order_line'
ORDER BY ordinal_position;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_sales_order_line` AS
SELECT
  CAST(order_line_id AS INT64) AS order_line_id,
  CAST(order_id AS INT64) AS order_id,
  CAST(product_id AS INT64) AS product_id,
  CAST(quantity AS INT64) AS quantity,
  SAFE_CAST(unit_price AS NUMERIC) AS unit_price,
  SAFE_CAST(discount_amount AS NUMERIC) AS discount_amount,
  SAFE_CAST(tax_amount AS NUMERIC) AS tax_amount,
  SAFE_CAST(
    (quantity * unit_price) - discount_amount + tax_amount
    AS NUMERIC
  ) AS sales_amount,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'mysql_retail_oltp' AS source_system,
  '20260311_batch1' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_sales_order_line`
WHERE order_line_id IS NOT NULL;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_sales_order_line`
ORDER BY order_line_id
LIMIT 20;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.sales_order_line` AS
SELECT
  order_line_id,
  order_id,
  product_id,
  quantity,
  unit_price,
  discount_amount,
  tax_amount,
  sales_amount,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_sales_order_line`
WHERE order_line_id IS NOT NULL
  AND order_id IS NOT NULL
  AND product_id IS NOT NULL
  AND quantity > 0
  AND unit_price >= 0
  AND discount_amount >= 0
  AND tax_amount >= 0
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY order_line_id
  ORDER BY ingestion_ts DESC
) = 1;


SELECT
  COUNT(*) AS total_order_lines,
  COUNT(DISTINCT order_line_id) AS distinct_order_line_ids
FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line`;


SELECT
  COUNT(*) AS invalid_lines
FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line`
WHERE order_line_id IS NULL
   OR order_id IS NULL
   OR product_id IS NULL
   OR quantity <= 0
   OR unit_price < 0
   OR discount_amount < 0
   OR tax_amount < 0;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_payment`
LIMIT 20;


SELECT
  column_name,
  data_type
FROM `YOUR_PROJECT_ID.retail_stg_raw.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'tmp_payment'
ORDER BY ordinal_position;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg_raw.stg_payment` AS
SELECT
  CAST(payment_id AS INT64) AS payment_id,
  CAST(order_id AS INT64) AS order_id,
  payment_datetime,
  UPPER(TRIM(payment_method)) AS payment_method,
  SAFE_CAST(amount AS NUMERIC) AS amount,
  CURRENT_TIMESTAMP() AS ingestion_ts,
  'mysql_retail_oltp' AS source_system,
  '20260311_batch1' AS batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.tmp_payment`
WHERE payment_id IS NOT NULL;


SELECT *
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_payment`
ORDER BY payment_id
LIMIT 20;


CREATE OR REPLACE TABLE `YOUR_PROJECT_ID.retail_stg.payment` AS
SELECT
  payment_id,
  order_id,
  payment_datetime,
  UPPER(TRIM(payment_method)) AS payment_method,
  amount,
  ingestion_ts,
  source_system,
  batch_id
FROM `YOUR_PROJECT_ID.retail_stg_raw.stg_payment`
WHERE payment_id IS NOT NULL
  AND order_id IS NOT NULL
  AND amount > 0
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY payment_id
  ORDER BY ingestion_ts DESC
) = 1;


SELECT
  COUNT(*) AS total_payments,
  COUNT(DISTINCT payment_id) AS distinct_payment_ids
FROM `YOUR_PROJECT_ID.retail_stg.payment`;


SELECT
  COUNT(*) AS invalid_payments
FROM `YOUR_PROJECT_ID.retail_stg.payment`
WHERE payment_id IS NULL
   OR order_id IS NULL
   OR amount <= 0;


SELECT DISTINCT payment_method
FROM `YOUR_PROJECT_ID.retail_stg.payment`
ORDER BY payment_method;


SELECT 'category' AS table_name, COUNT(*) AS row_count
FROM `YOUR_PROJECT_ID.retail_stg.category`
UNION ALL
SELECT 'product', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.product`
UNION ALL
SELECT 'customer', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.customer`
UNION ALL
SELECT 'store', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.store`
UNION ALL
SELECT 'employee', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.employee`
UNION ALL
SELECT 'sales_order', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.sales_order`
UNION ALL
SELECT 'sales_order_line', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line`
UNION ALL
SELECT 'payment', COUNT(*) FROM `YOUR_PROJECT_ID.retail_stg.payment`;


SELECT COUNT(*) AS orphan_order_lines
FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line` l
LEFT JOIN `YOUR_PROJECT_ID.retail_stg.sales_order` o
  ON l.order_id = o.order_id
WHERE o.order_id IS NULL;


SELECT COUNT(*) AS orphan_products
FROM `YOUR_PROJECT_ID.retail_stg.sales_order_line` l
LEFT JOIN `YOUR_PROJECT_ID.retail_stg.product` p
  ON l.product_id = p.product_id
WHERE p.product_id IS NULL;


SELECT COUNT(*) AS orphan_payments
FROM `YOUR_PROJECT_ID.retail_stg.payment` p
LEFT JOIN `YOUR_PROJECT_ID.retail_stg.sales_order` o
  ON p.order_id = o.order_id
WHERE o.order_id IS NULL;


SELECT COUNT(*) AS orphan_employees
FROM `YOUR_PROJECT_ID.retail_stg.employee` e
LEFT JOIN `YOUR_PROJECT_ID.retail_stg.store` s
  ON e.store_id = s.store_id
WHERE s.store_id IS NULL;


SELECT COUNT(*) AS orphan_product_categories
FROM `YOUR_PROJECT_ID.retail_stg.product` p
LEFT JOIN `YOUR_PROJECT_ID.retail_stg.category` c
  ON p.category_id = c.category_id
WHERE c.category_id IS NULL;

