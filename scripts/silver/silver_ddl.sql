
/*
=================================================================
DDL Script: Create Silver Tables
=================================================================
Script Purpose: 
    This script creates tables in the 'silver' schema, dropping existing 
    tables if they already exist.
    Run this script to redefine the DDL structure of 'silver' tables
=====================================================================
*/

-- DDL FOR THE TABLES
IF OBJECT_ID ('silver.crm_customers', 'U') IS NOT NULL
		DROP TABLE silver.crm_customers;
CREATE TABLE silver.crm_customers(
	customer_id NVARCHAR(100),
	customer_unique_id NVARCHAR(100),
	customer_zip_code_prefix INT,
	customer_city NVARCHAR(50),
	customer_state NVARCHAR(50),
	customer_region_key NVARCHAR(15),
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.crm_geolocation', 'U') IS NOT NULL
		DROP TABLE silver.crm_geolocation;
CREATE TABLE silver.crm_geolocation(
	geolocation_zip_code_prefix INT,
	geolocation_lat DECIMAL(17,13),
	geolocation_lng DECIMAL(17,13),
	geolocation_city NVARCHAR(50),
	geolocation_state NVARCHAR(50),
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.crm_order_reviews', 'U') IS NOT NULL
		DROP TABLE silver.crm_order_reviews;
CREATE TABLE silver.crm_order_reviews(
	review_id NVARCHAR(100),
	order_id NVARCHAR(100),
	review_score INT,
	review_comment_title NVARCHAR(50),
	review_comment_message NVARCHAR(MAX),
	review_creation_date DATETIME,
	review_answer_timestamp DATETIME,
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.erp_order_items', 'U') IS NOT NULL
		DROP TABLE silver.erp_order_items;
CREATE TABLE silver.erp_order_items(
	order_id NVARCHAR(100),
	order_item_id INT,
	product_id NVARCHAR(100),
	seller_id NVARCHAR(100),
	shipping_limit_date DATETIME,
	price DECIMAL(6,2),
	freight_value DECIMAL(6,2),
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.erp_order_payments', 'U') IS NOT NULL
		DROP TABLE silver.erp_order_payments;
CREATE TABLE silver.erp_order_payments(
	order_id NVARCHAR(100),
	payment_sequential INT,
	payment_type NVARCHAR(20),
	payment_installments INT,
	payment_value DECIMAL(8,2),
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.erp_orders', 'U') IS NOT NULL
		DROP TABLE silver.erp_orders;
CREATE TABLE silver.erp_orders(
	order_id NVARCHAR(100),
	customer_id NVARCHAR(50),
	order_status NVARCHAR(15),
	order_purchase_timestamp DATETIMEOFFSET,
	order_approved_at DATETIMEOFFSET,
	order_delivered_carrier_date DATETIMEOFFSET,
	order_delivered_customer_date DATETIMEOFFSET,
	order_estimated_delivery_date DATETIMEOFFSET,
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.erp_product_category_name_translation', 'U') IS NOT NULL
		DROP TABLE silver.erp_product_category_name_translation;
CREATE TABLE silver.erp_product_category_name_translation(
	product_category_name NVARCHAR(100),
	product_category_name_english NVARCHAR(100),
	dwh_create_date DATETIME2 DEFAULT GETDATE()

);

IF OBJECT_ID ('silver.erp_products', 'U') IS NOT NULL
		DROP TABLE silver.erp_products;
CREATE TABLE silver.erp_products(
	product_id NVARCHAR(50),
	product_category_name NVARCHAR(50),
	product_name_lenght INT,
	product_description_lenght INT,
	product_photos_qty INT,
	product_weight_g INT,
	product_length_cm INT,
	product_height_cm INT,
	product_width_cm INT,
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.erp_sellers', 'U') IS NOT NULL
		DROP TABLE  silver.erp_sellers;
CREATE TABLE silver.erp_sellers(
	seller_id NVARCHAR(50),
	seller_zip_code_prefix INT,
	seller_city NVARCHAR(50),
	seller_state NVARCHAR(50),
	dwh_create_date DATETIME2 DEFAULT GETDATE()
)


