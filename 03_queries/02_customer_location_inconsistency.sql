-- PART B - Q7
-- Detect customers with inconsistent location data
-- Same customer_unique_id but different city/state

SELECT 
    customer_unique_id,
    COUNT(DISTINCT customer_city) AS city_count,
    COUNT(DISTINCT customer_state) AS state_count
FROM customers
GROUP BY customer_unique_id
HAVING city_count > 1 
   OR state_count > 1;
   