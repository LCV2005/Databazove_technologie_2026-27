\set ON_ERROR_STOP on

SELECT 'CREATE DATABASE northwind_dbt'
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_database
    WHERE datname = 'northwind_dbt'
)
\gexec

\connect northwind_dbt

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.categories (
    categoryid INTEGER PRIMARY KEY,
    categoryname VARCHAR(50) NOT NULL,
    description TEXT
);

CREATE TABLE IF NOT EXISTS bronze.customers (
    customerid INTEGER PRIMARY KEY,
    customername VARCHAR(100) NOT NULL,
    contactname VARCHAR(100),
    address VARCHAR(100),
    city VARCHAR(50),
    postalcode VARCHAR(20),
    country VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS bronze.employees (
    employeeid INTEGER PRIMARY KEY,
    lastname VARCHAR(50) NOT NULL,
    firstname VARCHAR(50) NOT NULL,
    birthdate TIMESTAMP NOT NULL,
    photo VARCHAR(100),
    notes TEXT
);

CREATE TABLE IF NOT EXISTS bronze.orderdetails (
    orderdetailid INTEGER PRIMARY KEY,
    orderid INTEGER NOT NULL,
    productid INTEGER NOT NULL,
    quantity INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    orderid INTEGER PRIMARY KEY,
    customerid INTEGER NOT NULL,
    employeeid INTEGER NOT NULL,
    orderdate TIMESTAMP NOT NULL,
    shipperid INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.products (
    productid INTEGER PRIMARY KEY,
    productname VARCHAR(100) NOT NULL,
    supplierid INTEGER NOT NULL,
    categoryid INTEGER NOT NULL,
    unit VARCHAR(100),
    price NUMERIC(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS bronze.shippers (
    shipperid INTEGER PRIMARY KEY,
    shippername VARCHAR(100) NOT NULL,
    phone VARCHAR(30)
);

CREATE TABLE IF NOT EXISTS bronze.suppliers (
    supplierid INTEGER PRIMARY KEY,
    suppliername VARCHAR(100) NOT NULL,
    contactname VARCHAR(100),
    address VARCHAR(150),
    city VARCHAR(50),
    postalcode VARCHAR(20),
    country VARCHAR(50),
    phone VARCHAR(30)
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

\copy bronze.categories (categoryid, categoryname, description) FROM 'data\categories.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.customers (customerid, customername, contactname, address, city, postalcode, country) FROM 'data\customers.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.employees (employeeid, lastname, firstname, birthdate, photo, notes) FROM 'data\employees.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.orderdetails (orderdetailid, orderid, productid, quantity) FROM 'data\orderdetails.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.orders (orderid, customerid, employeeid, orderdate, shipperid) FROM 'data\orders.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.products (productid, productname, supplierid, categoryid, unit, price) FROM 'data\products.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.shippers (shipperid, shippername, phone) FROM 'data\shippers.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy bronze.suppliers (supplierid, suppliername, contactname, address, city, postalcode, country, phone) FROM 'data\suppliers.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')

COMMIT;
