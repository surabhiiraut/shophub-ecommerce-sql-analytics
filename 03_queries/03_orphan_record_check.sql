-- PART B - Q8

-- Orphan Check: order_items referencing missing orders

SELECT oi.*
FROM order_items oi
LEFT JOIN orders o 
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Orphan Check: order_items referencing missing products

SELECT oi.*
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- PART B - Q9
-- Customers with no orders

SELECT c.*
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;