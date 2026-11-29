
/*
=================================================================
Quality Checks
=================================================================
Script Purpose: 
    This script performs various quality checks for data consistency, accuracy, 
	and standardization across the 'silver schema'. It includes checks for 
		- Null and duplicated primary keys
 		- Data standardization and consistency
		- Data consistency between related fields
		- Checks for unwanted spaces

Usage note: 
	 	- Run these checks after loading data loading the silver layer
		- Investigate and resolve any discrepancies found during the checks
=====================================================================
*/

-- SILVER CLEANING CHECK (customers) ----------------

-- check for Nulls or duplicates in primary key
-- Expected Result: No Result



SELECT 
customer_id,
count(*)
FROM silver.crm_customers
GROUP BY customer_id
HAVING count(*) > 1 or customer_id is NULL


-- Check for unwanted spaces
-- Expectation: No result
select
customer_city
from silver.crm_customers
where customer_city != TRIM(customer_city)

-- capitalize each word
SELECT
    STRING_AGG(
        UPPER(LEFT(value, 1)) + LOWER(SUBSTRING(value, 2, LEN(value))),
        ' '
    ) WITHIN GROUP (ORDER BY ordinal) AS customer_city
FROM silver.crm_customers
CROSS APPLY STRING_SPLIT(customer_city, ' ', 1)
GROUP BY customer_id;


-- check distinct values
select 
distinct customer_state
from silver.crm_customers
Group by customer_state

select * from silver.crm_customers


 -- SILVER CLEANING CHECK (geolocation)----------------
 -- check for unwanted spaces
-- Expected Result: No Result
select
geolocation_city
from silver.crm_geolocation
where geolocation_city != TRIM(geolocation_city);

-- capitalize first letter 
SELECT
    g.geolocation_zip_code_prefix,
    g.geolocation_lat,
    g.geolocation_lng,
    STRING_AGG(
        UPPER(LEFT(s.value, 1)) + LOWER(SUBSTRING(s.value, 2, LEN(s.value))),
        ' '
    ) WITHIN GROUP (ORDER BY s.ordinal) AS geolocation_city,
    geolocation_state
FROM (
    SELECT DISTINCT geolocation_zip_code_prefix, geolocation_lat,
                    geolocation_lng, geolocation_city,geolocation_state
    FROM silver.crm_geolocation
) g
CROSS APPLY STRING_SPLIT(g.geolocation_city, ' ', 1) s
GROUP BY g.geolocation_zip_code_prefix, g.geolocation_lat,
         g.geolocation_lng, g.geolocation_city,geolocation_state;


-- Map state code to state name
select
CASE UPPER(geolocation_state) -- Map state code to state name
     WHEN 'AC' THEN 'Acre'
     WHEN 'AM' THEN 'Amazonas'
     WHEN 'AP' THEN 'Amapa'
     WHEN 'PA' THEN 'Para'
     WHEN 'RO' THEN 'Rondonia'
     WHEN 'RR' THEN 'Roraima'
     WHEN 'TO' THEN 'Tocantins'
     WHEN 'AL' THEN 'Alagoas'
     WHEN 'BA' THEN 'Bahia'
     WHEN 'CE' THEN 'Ceara'
     WHEN 'MA' THEN 'Maranhao'
     WHEN 'PB' THEN 'Paraiba'
     WHEN 'PE' THEN 'Pernambuco'
     WHEN 'PI' THEN 'Piaui'
     WHEN 'RN' THEN 'Rio Grande do Norte'
     WHEN 'SE' THEN 'Sergipe'
     WHEN 'DF' THEN 'Distrito Federal (Brasília)'
     WHEN 'GO' THEN 'Goiás'
     WHEN 'MT' THEN 'Mato Grosso'
     WHEN 'MS' THEN 'Mato Grosso do Sul'
     WHEN 'ES' THEN 'Espírito Santo'
     WHEN 'MG' THEN 'Minas Gerais'
     WHEN 'RJ' THEN 'Rio de Janeiro'
     WHEN 'SP' THEN 'Sao Paolo'
     WHEN 'PR' THEN 'Parana'
     WHEN 'RS' THEN 'Rio Grande do Sul' 
     WHEN 'SC' THEN 'Santa Catarina'
END AS geolocation_state
from bronze.crm_geolocation;

-- SILVER CLEANING CHECK (order_review)----------------
-- check for Nulls 
-- Expected Result: No Result

select
review_id
from bronze.crm_order_reviews
where review_id IS NULL 
    AND order_id IS NULL 
    AND review_score is NULL;

-- change null values to n/a in review_comment_title
select
CASE WHEN review_comment_title  IS NULL THEN 'n/a'
	 ELSE review_comment_title
END  AS review_comment_title 
from silver.crm_order_reviews

-- change null values to n/a in review_comment_title
select
    CASE WHEN review_comment_message IS NULL THEN 'n/a'
    ELSE review_comment_message
END AS review_comment_message
from silver.crm_order_reviews

---- change null values to n/a in order_items

select 
order_id,
order_item_id,
product_id,
seller_id,
shipping_limit_date,
price,
freight_value
from bronze.erp_order_items
where order_id IS NULL
      AND order_item_id IS NULL 
      AND product_id IS NULL
      AND seller_id IS NULL
      AND shipping_limit_date IS NULL
      AND price IS NULL
      AND freight_value IS NULL


-- check for null values in order_items table
select 
order_id,
order_item_id,
product_id,
seller_id,
shipping_limit_date,
price,
freight_value
from bronze.erp_order_items
where order_id IS NULL
      AND order_item_id IS NULL 
      AND product_id IS NULL
      AND seller_id IS NULL
      AND shipping_limit_date IS NULL
      AND price IS NULL
      AND freight_value IS NULL

-- check for null values in order_payments table
select 
* 
from bronze.erp_order_payments
where order_id IS NULL
  AND payment_sequential IS NULL
  AND payment_type IS NUll
  AND payment_installments IS NULL
  AND Payment_value IS NULL

  -- check for null values in Product category name translation
  select
  product_category_name,
  product_category_name_english
  FROM bronze.erp_product_category_name_translation
  WHERE  product_category_name IS NULL
         AND product_category_name_english IS NULL

-- check null vales in product
--expected outcome: no outcome
  select
  product_category_name,
  product_name_lenght,
  product_description_lenght,
  product_photos_qty
  from silver.erp_products
  where product_category_name is null
        AND product_name_lenght is null
        AND product_description_lenght is null
        AND product_photos_qty IS NULL

-- check null vales in seller ID
-- outcome: none
 select 
  seller_id
  from bronze.erp_sellers
  where seller_id is null

-- check for duplicates in seller_id
-- result: none
select 
  seller_id,
  count(*)
  from bronze.erp_sellers
  Group by seller_id
  having count(*) > 1;

  select 
  seller_zip_code_prefix
  from silver.erp_sellers
  where seller_zip_code_prefix is null
       
        


