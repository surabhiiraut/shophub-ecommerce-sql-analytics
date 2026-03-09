SELECT 
    customer_id,
    COUNT(*)
FROM customers_raw
GROUP BY customer_id
HAVING COUNT(*) > 1;