\set ON_ERROR_STOP on

SELECT 'CREATE DATABASE northwind_elt'
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_database
    WHERE datname = 'northwind_elt'
)
\gexec

\connect northwind_elt

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.categories (
    category_id INTEGER PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    description TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100) NOT NULL,
    address VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    postal_code VARCHAR(20),
    country VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.employees (
    employee_id INTEGER PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    birth_date TIMESTAMP NOT NULL,
    photo VARCHAR(100) NOT NULL,
    notes TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.orderdetails (
    order_detail_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity SMALLINT NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    order_date TIMESTAMP NOT NULL,
    shipper_id INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    supplier_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    unit VARCHAR(100) NOT NULL,
    price NUMERIC(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.shippers (
    shipper_id INTEGER PRIMARY KEY,
    shipper_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(50) NOT NULL,
    phone VARCHAR(30) NOT NULL
);

BEGIN;

TRUNCATE TABLE
    bronze.orderdetails,
    bronze.orders,
    bronze.products,
    bronze.categories,
    bronze.customers,
    bronze.employees,
    bronze.shippers,
    bronze.suppliers;

\copy bronze.categories (category_id, category_name, description) FROM '..\Data\categories.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.customers (customer_id, customer_name, contact_name, address, city, postal_code, country) FROM '..\Data\customers.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.employees (employee_id, last_name, first_name, birth_date, photo, notes) FROM '..\Data\employees.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.orderdetails (order_detail_id, order_id, product_id, quantity) FROM '..\Data\orderdetails.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.orders (order_id, customer_id, employee_id, order_date, shipper_id) FROM '..\Data\orders.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.products (product_id, product_name, supplier_id, category_id, unit, price) FROM '..\Data\products.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.shippers (shipper_id, shipper_name, phone) FROM '..\Data\shippers.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.suppliers (supplier_id, supplier_name, contact_name, address, city, postal_code, country, phone) FROM '..\Data\suppliers.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')

COMMIT;
