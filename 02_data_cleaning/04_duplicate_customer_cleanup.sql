WITH ranked_customers AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY customer_unique_id
               ORDER BY customer_id DESC
           ) AS rn
    FROM customers_raw
)
SELECT *
FROM ranked_customers
WHERE rn > 1;