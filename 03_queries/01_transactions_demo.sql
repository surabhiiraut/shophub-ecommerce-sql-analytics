-- Part B Q6

-- TRANSACTION DEMO - SUCCESS CASE

START TRANSACTION;
INSERT INTO customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
VALUES (
    'test_customer_001',
    'unique_test_001',
    12345,
    'TestCity',
    'TS'
);
COMMIT;

SELECT * 
FROM customers
WHERE customer_id = 'test_customer_001';

-- TRANSACTION DEMO - FAILURE CASE

SET autocommit = 0;
START TRANSACTION;

INSERT INTO customers VALUES (
'test_customer_004',
'unique_test_004',
11111,
'TestCity',
'TS'
);

INSERT INTO customers VALUES (
'test_customer_004',
'another_unique',
99999,
'ErrorCity',
'EC'
);

ROLLBACK;

SELECT * FROM customers
WHERE customer_id = 'test_customer_004';