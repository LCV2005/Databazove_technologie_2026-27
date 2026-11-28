\set ON_ERROR_STOP on
\connect northwind_elt

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    day_of_month SMALLINT NOT NULL,
    day_of_week SMALLINT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    month_number SMALLINT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter_number SMALLINT NOT NULL,
    year_number SMALLINT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_customer (
    customer_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL UNIQUE,
    customer_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100) NOT NULL,
    address VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    postal_code VARCHAR(20),
    country VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_employee (
    employee_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id INTEGER NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE NOT NULL,
    photo VARCHAR(100) NOT NULL,
    notes TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_shipper (
    shipper_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipper_id INTEGER NOT NULL UNIQUE,
    shipper_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_product (
    product_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER NOT NULL UNIQUE,
    product_name VARCHAR(100) NOT NULL,
    unit VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL,
    category_id INTEGER NOT NULL,
    category_name VARCHAR(50) NOT NULL,
    category_description TEXT NOT NULL,
    supplier_id INTEGER NOT NULL,
    supplier_name VARCHAR(100) NOT NULL,
    supplier_contact_name VARCHAR(100) NOT NULL,
    supplier_address VARCHAR(150) NOT NULL,
    supplier_city VARCHAR(50) NOT NULL,
    supplier_postal_code VARCHAR(20) NOT NULL,
    supplier_country VARCHAR(50) NOT NULL,
    supplier_phone VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.fact_order (
    fact_order_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_detail_id INTEGER NOT NULL UNIQUE,
    order_id INTEGER NOT NULL,
    date_key INTEGER NOT NULL REFERENCES gold.dim_date (date_key),
    customer_key INTEGER NOT NULL REFERENCES gold.dim_customer (customer_key),
    employee_key INTEGER NOT NULL REFERENCES gold.dim_employee (employee_key),
    shipper_key INTEGER NOT NULL REFERENCES gold.dim_shipper (shipper_key),
    product_key INTEGER NOT NULL REFERENCES gold.dim_product (product_key),
    quantity SMALLINT NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL,
    line_total NUMERIC(12, 2) NOT NULL
);

CREATE INDEX IF NOT EXISTS ix_fact_order_customer_key ON gold.fact_order (customer_key);
CREATE INDEX IF NOT EXISTS ix_fact_order_employee_key ON gold.fact_order (employee_key);
CREATE INDEX IF NOT EXISTS ix_fact_order_shipper_key ON gold.fact_order (shipper_key);
CREATE INDEX IF NOT EXISTS ix_fact_order_product_key ON gold.fact_order (product_key);
CREATE INDEX IF NOT EXISTS ix_fact_order_date_key ON gold.fact_order (date_key);

BEGIN;

TRUNCATE TABLE
    gold.fact_order,
    gold.dim_date,
    gold.dim_customer,
    gold.dim_employee,
    gold.dim_shipper,
    gold.dim_product
RESTART IDENTITY;

INSERT INTO gold.dim_date (
    date_key,
    full_date,
    day_of_month,
    day_of_week,
    day_name,
    month_number,
    month_name,
    quarter_number,
    year_number
)
SELECT DISTINCT
    TO_CHAR(order_date::DATE, 'YYYYMMDD')::INTEGER,
    order_date::DATE,
    EXTRACT(DAY FROM order_date)::SMALLINT,
    EXTRACT(ISODOW FROM order_date)::SMALLINT,
    TRIM(TO_CHAR(order_date, 'Day')),
    EXTRACT(MONTH FROM order_date)::SMALLINT,
    TRIM(TO_CHAR(order_date, 'Month')),
    EXTRACT(QUARTER FROM order_date)::SMALLINT,
    EXTRACT(YEAR FROM order_date)::SMALLINT
FROM silver.stg_orders
ORDER BY 2;

INSERT INTO gold.dim_customer (
    customer_id,
    customer_name,
    contact_name,
    address,
    city,
    postal_code,
    country
)
SELECT customer_id, customer_name, contact_name, address, city, postal_code, country
FROM silver.stg_customers
ORDER BY customer_id;

INSERT INTO gold.dim_employee (
    employee_id,
    first_name,
    last_name,
    birth_date,
    photo,
    notes
)
SELECT employee_id, first_name, last_name, birth_date::DATE, photo, notes
FROM silver.stg_employees
ORDER BY employee_id;

INSERT INTO gold.dim_shipper (shipper_id, shipper_name, phone)
SELECT shipper_id, shipper_name, phone
FROM silver.stg_shippers
ORDER BY shipper_id;

INSERT INTO gold.dim_product (
    product_id,
    product_name,
    unit,
    unit_price,
    category_id,
    category_name,
    category_description,
    supplier_id,
    supplier_name,
    supplier_contact_name,
    supplier_address,
    supplier_city,
    supplier_postal_code,
    supplier_country,
    supplier_phone
)
SELECT
    p.product_id,
    p.product_name,
    p.unit,
    p.price,
    c.category_id,
    c.category_name,
    c.description,
    s.supplier_id,
    s.supplier_name,
    s.contact_name,
    s.address,
    s.city,
    s.postal_code,
    s.country,
    s.phone
FROM silver.stg_products AS p
JOIN silver.stg_categories AS c ON c.category_id = p.category_id
JOIN silver.stg_suppliers AS s ON s.supplier_id = p.supplier_id
ORDER BY p.product_id;

INSERT INTO gold.fact_order (
    order_detail_id,
    order_id,
    date_key,
    customer_key,
    employee_key,
    shipper_key,
    product_key,
    quantity,
    unit_price,
    line_total
)
SELECT
    od.order_detail_id,
    o.order_id,
    d.date_key,
    c.customer_key,
    e.employee_key,
    sh.shipper_key,
    p.product_key,
    od.quantity,
    p.unit_price,
    od.quantity * p.unit_price
FROM silver.stg_orderdetails AS od
JOIN silver.stg_orders AS o ON o.order_id = od.order_id
JOIN gold.dim_date AS d ON d.full_date = o.order_date::DATE
JOIN gold.dim_customer AS c ON c.customer_id = o.customer_id
JOIN gold.dim_employee AS e ON e.employee_id = o.employee_id
JOIN gold.dim_shipper AS sh ON sh.shipper_id = o.shipper_id
JOIN gold.dim_product AS p ON p.product_id = od.product_id
ORDER BY od.order_detail_id;

COMMIT;
