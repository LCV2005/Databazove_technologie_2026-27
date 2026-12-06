SELECT
    orderid::integer AS order_id,
    customerid::integer AS customer_id,
    employeeid::integer AS employee_id,
    orderdate::date AS order_date,
    shipperid::integer AS shipper_id
FROM {{ source('bronze', 'orders') }}
