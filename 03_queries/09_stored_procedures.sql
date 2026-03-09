-- ======================================================
-- PART G - Q29
-- Stored Procedure: Dynamic Discount Calculation (Corrected)
-- ======================================================

DROP PROCEDURE IF EXISTS calculate_discount;

DELIMITER $$

CREATE PROCEDURE calculate_discount(IN p_order_id VARCHAR(50))
BEGIN

    DECLARE v_customer_unique_id VARCHAR(50);
    DECLARE v_order_value DECIMAL(10,2);
    DECLARE v_previous_orders INT;
    DECLARE v_discount DECIMAL(5,2);

    -- Get customer_unique_id
    SELECT c.customer_unique_id
    INTO v_customer_unique_id
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_id = p_order_id;

    -- Calculate order value
    SELECT SUM(payment_value)
    INTO v_order_value
    FROM order_payments
    WHERE order_id = p_order_id;

    -- Count previous orders using customer_unique_id
    SELECT COUNT(*)
    INTO v_previous_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE c.customer_unique_id = v_customer_unique_id
      AND o.order_purchase_timestamp <
          (SELECT order_purchase_timestamp 
           FROM orders 
           WHERE order_id = p_order_id);

    -- Discount Logic (priority based)
    IF v_previous_orders = 0 THEN
        SET v_discount = 0.15;

    ELSEIF v_order_value > 500 THEN
        SET v_discount = 0.10;

    ELSEIF v_previous_orders >= 5 THEN
        SET v_discount = 0.05;

    ELSE
        SET v_discount = 0.00;
    END IF;

    -- Return result
    SELECT 
        p_order_id AS order_id,
        v_order_value AS order_value,
        v_previous_orders AS previous_orders,
        v_discount AS discount_rate,
        v_order_value * v_discount AS discount_amount,
        v_order_value - (v_order_value * v_discount) AS final_price;

END $$

DELIMITER ;

CALL calculate_discount('ff89ef7b3952bba5ac06d61c4a79ffbe');