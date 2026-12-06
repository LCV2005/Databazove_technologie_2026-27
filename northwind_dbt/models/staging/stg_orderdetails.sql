SELECT
    orderdetailid::integer AS order_detail_id,
    orderid::integer AS order_id,
    productid::integer AS product_id,
    quantity::integer AS quantity
FROM {{ source('bronze', 'orderdetails') }}
