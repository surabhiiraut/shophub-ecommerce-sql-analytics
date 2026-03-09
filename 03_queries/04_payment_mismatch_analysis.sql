-- PART B - Q10
-- Detect payment mismatch (Potential Fraud)


WITH item_totals AS (
    SELECT 
        order_id,
        SUM(price + freight_value) AS calculated_order_total
    FROM order_items
    GROUP BY order_id
),

payment_totals AS (
    SELECT 
        order_id,
        SUM(payment_value) AS payment_total
    FROM order_payments
    GROUP BY order_id
)

SELECT 
    i.order_id,
    i.calculated_order_total,
    p.payment_total,
    (p.payment_total - i.calculated_order_total) AS difference
FROM item_totals i
JOIN payment_totals p
    ON i.order_id = p.order_id
WHERE ROUND(p.payment_total, 2) 
      != ROUND(i.calculated_order_total, 2);
      
      
      
      WITH item_totals AS (
    SELECT 
        order_id,
        SUM(price + freight_value) AS calculated_order_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT 
        order_id,
        SUM(payment_value) AS payment_total
    FROM order_payments
    GROUP BY order_id
),
diffs AS (
    SELECT 
        i.order_id,
        p.payment_total - i.calculated_order_total AS difference
    FROM item_totals i
    JOIN payment_totals p
        ON i.order_id = p.order_id
)

SELECT
    CASE
        WHEN ABS(difference) < 0.05 THEN 'Rounding Noise (< 5 cents)'
        WHEN ABS(difference) < 5 THEN 'Small Difference (< 5)'
        WHEN ABS(difference) < 50 THEN 'Medium Difference (5-50)'
        ELSE 'Large Difference (> 50)'
    END AS category,
    COUNT(*) AS count_orders
FROM diffs
WHERE difference != 0
GROUP BY category
ORDER BY count_orders DESC;