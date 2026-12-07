/*
=================================================================
DDL Script: Create Gold Views
=================================================================
Script Purpose: 
    This script creates views for the Gold layer in the date warehouse. 
    The gold layer represents the final dimensional and fact tables (star schema)

  Each view performs transformation and combine data from Silver layer to produce 
  clean a clean, enriched and business ready dataset

Usage: 
  Thia views can be queried for analytics and reporting
=====================================================================
*/

=================================================================
-- Create dimension: gold.dim_customers
=================================================================
CREATE VIEW gold.dim_customers AS
SELECT
	ROW_NUMBER() OVER (ORDER BY customer_unique_id) AS customer_key,
	ci.customer_unique_id,
	ci.customer_zip_code_prefix,
	ci.customer_city,
	ci.customer_state,
	ci.customer_region_key,
	cg.geolocation_lat,
	cg.geolocation_lng
FROM silver.crm_customers ci
LEFT JOIN silver.crm_geolocation cg
ON ci.customer_zip_code_prefix = cg.geolocation_zip_code_prefix;


=================================================================
-- Create dimension: gold.dim_products
=================================================================

CREATE VIEW gold.dim_products AS
SELECT
	ROW_NUMBER() OVER (ORDER BY product_id) AS product_key,
	p.product_id,
	p.product_category_name,
	p.product_name_lenght,
	p.product_photos_qty,
	p.product_weight_g,
	p.product_length_cm,
	p.product_height_cm,
	p.product_width_cm,
	t.product_category_name_english
FROM silver.erp_products p
LEFT JOIN silver.erp_product_category_name_translation t
ON p.product_category_name = t.product_category_name;


=================================================================
-- Create dimension: gold.dim_sellers
=================================================================

CREATE VIEW gold.dim_sellers AS
SELECT
ROW_NUMBER() OVER (ORDER BY seller_id) AS seller_key,
s.seller_id,
s.seller_zip_code_prefix,
s.seller_city,
s.seller_state,
g.geolocation_lat,
g.geolocation_lng,
g.geolocation_city,
g.geolocation_state
from silver.erp_sellers s
LEFT JOIN silver.crm_geolocation g
ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix



=================================================================
-- Create dimension: gold.dim_date
=================================================================
CREATE OR ALTER VIEW gold.dim_date AS
WITH nums AS (
    SELECT TOP (1096)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
),
dates AS (
    SELECT DATEADD(DAY, n, CAST('2016-01-01' AS DATE)) AS d
    FROM nums
)
SELECT
    CAST(CONVERT(CHAR(8), d, 112) AS INT)  AS date_key,
    d                                      AS full_date,
    YEAR(d)                                AS [year],
    DATEPART(QUARTER, d)                   AS [quarter],
    MONTH(d)                               AS [month],
    DATENAME(MONTH, d)                     AS month_name,
    DAY(d)                                 AS [day],
    DATENAME(WEEKDAY, d)                   AS weekday_name,
    CASE WHEN DATEDIFF(DAY, '19000107', d) % 7 IN (0, 6)
         THEN 1 ELSE 0 END                 AS is_weekend
FROM dates;

=================================================================
-- Create fact: gold.fact_orders
=================================================================

CREATE VIEW gold.fact_orders AS
SELECT
	o.order_id,
	o.product_id,
	o.seller_id,
	o.order_item_id,
	o.shipping_limit_date,
	o.price,
	o.freight_value,
	r.customer_id,
	r.order_status,
	r.order_purchase_timestamp,
	r.order_approved_at,
	r.order_delivered_carrier_date,
	r.order_delivered_customer_date
FROM silver.erp_order_items o
LEFT JOIN silver.erp_orders r
ON o.order_id = r.order_id

=================================================================
-- Create fact: gold.fact_payments
=================================================================

CREATE VIEW gold.fact_payments AS
SELECT
order_id,
payment_sequential,
payment_type,
payment_installments,
payment_value
FROM silver.erp_order_payments;


=================================================================
-- Create fact: gold.fact_reviews
=================================================================
CREATE VIEW gold.fact_reviews AS
SELECT
	review_id,
	order_id,
	review_score,
	review_creation_date,
	review_answer_timestamp
FROM silver.crm_order_reviews
