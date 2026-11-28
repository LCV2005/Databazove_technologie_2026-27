\set ON_ERROR_STOP on
\connect northwind_elt

CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE VIEW silver.stg_categories AS
SELECT category_id, category_name, description
FROM bronze.categories;

CREATE OR REPLACE VIEW silver.stg_customers AS
SELECT customer_id, customer_name, contact_name, address, city, postal_code, country
FROM bronze.customers;

CREATE OR REPLACE VIEW silver.stg_employees AS
SELECT employee_id, last_name, first_name, birth_date, photo, notes
FROM bronze.employees;

CREATE OR REPLACE VIEW silver.stg_orderdetails AS
SELECT order_detail_id, order_id, product_id, quantity
FROM bronze.orderdetails;

CREATE OR REPLACE VIEW silver.stg_orders AS
SELECT order_id, customer_id, employee_id, order_date, shipper_id
FROM bronze.orders;

CREATE OR REPLACE VIEW silver.stg_products AS
SELECT product_id, product_name, supplier_id, category_id, unit, price
FROM bronze.products;

CREATE OR REPLACE VIEW silver.stg_shippers AS
SELECT shipper_id, shipper_name, phone
FROM bronze.shippers;

CREATE OR REPLACE VIEW silver.stg_suppliers AS
SELECT supplier_id, supplier_name, contact_name, address, city, postal_code, country, phone
FROM bronze.suppliers;
