-- Row Count Validation
SELECT COUNT(*) FROM customers_raw;
SELECT COUNT(*) FROM orders_raw;
SELECT COUNT(*) FROM order_items_raw;
SELECT COUNT(*) FROM products_raw;
SELECT COUNT(*) FROM sellers_raw;
SELECT COUNT(*) FROM order_payments_raw;
SELECT COUNT(*) FROM order_reviews_raw;
SELECT COUNT(*) FROM geolocation_raw;


-- NULL checks in orders_raw
SELECT COUNT(*) 
FROM orders_raw
WHERE order_delivered_customer_date IS NULL;
SELECT COUNT(*) 
FROM orders_raw
WHERE order_delivered_carrier_date IS NULL;
SELECT COUNT(*) 
FROM orders_raw
WHERE order_approved_at IS NULL;

-- Invalid date detection
SELECT order_status,
       order_purchase_timestamp,
       order_approved_at,
       order_delivered_carrier_date,
       order_delivered_customer_date
FROM orders_raw
LIMIT 20;

-- Logical inconsistencies
SELECT COUNT(*)
FROM orders_raw
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Convert zero dates to NULL
UPDATE orders_raw
SET order_delivered_customer_date = NULL
WHERE order_delivered_customer_date < '1900-01-01';

UPDATE orders_raw
SET order_delivered_carrier_date = NULL
WHERE order_delivered_carrier_date < '1900-01-01';

SELECT COUNT(*)
FROM orders_raw
WHERE order_delivered_customer_date < '1900-01-01';

-- marked as delivered but have NULL delivery dates
SELECT COUNT(*)
FROM orders_raw
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NULL;

-- checks for orders without customers
SELECT COUNT(*)
FROM orders_raw o
LEFT JOIN customers_raw c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- checks for order items without orders
SELECT COUNT(*)
FROM order_items_raw oi
LEFT JOIN orders_raw o
ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Payment mismatch check
SELECT COUNT(*) 
FROM (
    SELECT 
        o.order_id,
        item_total,
        payment_total
    FROM orders_raw o
    JOIN (
        SELECT order_id, 
               SUM(price + freight_value) AS item_total
        FROM order_items_raw
        GROUP BY order_id
    ) oi ON o.order_id = oi.order_id
    JOIN (
        SELECT order_id,
               SUM(payment_value) AS payment_total
        FROM order_payments_raw
        GROUP BY order_id
    ) op ON o.order_id = op.order_id
    WHERE item_total != payment_total
) t;

-- Product category check
SELECT COUNT(*)
FROM products_raw
WHERE product_category_name IS NULL;
SELECT COUNT(*)
FROM products_raw
WHERE product_category_name = '';

-- Convert empty product categories to NULL
UPDATE products_raw
SET product_category_name = NULL
WHERE product_category_name = '';

-- Duplicate customers check
SELECT customer_id, COUNT(*)
FROM customers_raw
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Customer unique id check
SELECT COUNT(*)
FROM (
    SELECT customer_unique_id
    FROM customers_raw
    GROUP BY customer_unique_id
    HAVING COUNT(*) > 1
) t;

-- orders without payments
SELECT COUNT(*)
FROM orders_raw o
LEFT JOIN order_payments_raw p
ON o.order_id = p.order_id
WHERE p.order_id IS NULL;

-- Order items referencing non-existent product
SELECT COUNT(*)
FROM order_items_raw oi
LEFT JOIN products_raw p
ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- payment value zero check
SELECT count(*)
FROM order_payments_raw
WHERE payment_value = 0;

-- zero or negative product prices chekc
SELECT COUNT(*)
FROM order_items_raw
WHERE price <= 0;

-- duplicate geolocation records check
SELECT COUNT(*) 
FROM geolocation_raw;
SELECT COUNT(*) 
FROM (
    SELECT 
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    FROM geolocation_raw
    GROUP BY 
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
) t;

-- reviews without matching order 
SELECT COUNT(*)
FROM order_reviews_raw r
LEFT JOIN orders_raw o
ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Orders with status = 'canceled' but still have delivery date
SELECT COUNT(*)
FROM orders_raw
WHERE order_status = 'canceled'
AND order_delivered_customer_date IS NOT NULL;

-- incorrect dates in orders 
SELECT COUNT(*)
FROM orders_raw
WHERE order_approved_at < '1900-01-01';

UPDATE orders_raw
SET order_approved_at = NULL
WHERE order_approved_at < '1900-01-01';

-- duplicate values in order review id
SELECT review_id, COUNT(*)
FROM order_reviews_raw
GROUP BY review_id
HAVING COUNT(*) > 1
LIMIT 10;

-- incorrect date in order review
SELECT COUNT(*)
FROM order_reviews_raw
WHERE review_creation_date < '1900-01-01';
SELECT COUNT(*)
FROM order_reviews_raw
WHERE review_answer_timestamp < '1900-01-01';

UPDATE order_reviews_raw
SET review_creation_date = NULL
WHERE review_creation_date < '1900-01-01';

UPDATE order_reviews_raw
SET review_answer_timestamp = NULL
WHERE review_answer_timestamp < '1900-01-01';
