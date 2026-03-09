# ShopHub Data Quality Analysis

## Overview
Dataset: Brazilian E-Commerce Public Dataset by Olist
Total Tables: 8
Total Records: ~1M+ rows

### Issue 1: Invalid Zero Datetime Values


Detected using logical threshold (< 1900-01-01).
- 2965 rows have invalid order_delivered_customer_date
- 1783 rows have invalid order_delivered_carrier_date

Root Cause:
- CSV import converted missing dates into invalid zero-datetime values.
- Many rows contain '0000-00-00 00:00:00' instead of NULL.

Impact:
- Breaks date and delivery time calculations
- Indicates improper CSV ingestion handling
- Affects SLA and shipping analytics
- Needs to be converted to NULL before analysis

### Issue 2: Logical Date Inconsistency

Many of the detected inconsistencies were caused by invalid zero-datetime values rather than true delivery-before-purchase errors.Impact:
- Indicates data corruption or incorrect timestamp handling
- Affects delivery performance KPIs

### Issue 3: Delivered Orders Without Delivery Date

8 orders have:
- order_status = 'delivered'
- order_delivered_customer_date IS NULL

Impact:
- Incorrect fulfillment metrics
- Skews delivery performance KPIs
- Indicates inconsistent order lifecycle tracking

### Issue 4: Payment and Order Total Mismatch

576 orders have mismatch between:

- SUM(order_items.price + freight_value)
- SUM(order_payments.payment_value)

Possible Reasons:
- Partial refunds
- Rounding differences
- Data entry issues
- Installment payment edge cases

Impact:
- Affects revenue calculations
- Can distort financial reporting

### Issue 5: Products with Empty Category Name

610 products have product_category_name = '' (empty string).

Root Cause:
CSV ingestion stored missing values as empty strings instead of NULL.

Impact:
- Breaks category-level revenue analysis
- Affects seasonal and product trend reports
- Causes grouping inconsistencies

### Issue 6: Duplicate Real-World Customers

2997 customer_unique_id values appear multiple times.


Explanation:
- customer_id is order-specific
- customer_unique_id represents the real customer

Implication:
- Customer Lifetime Value (CLV) calculations must use customer_unique_id
- Customer analysis must be performed using customer_unique_id instead of customer_id.

### Issue 7: Orders Without Payment Records

1 order exists in orders table without a corresponding record in order_payments table.

Impact:
- Revenue calculations may miss this order
- Indicates incomplete transaction lifecycle
- Should be investigated before financial reporting

### Issue 8: Zero Payment Values

9 records in order_payments have payment_value = 0.

Possible Causes:
- Fully discounted orders
- Refund processing
- Payment recording inconsistencies

Impact:
- Revenue calculations may include orders with no actual payment
- Requires business clarification before financial analysis

### Issue 9: Massive Duplicate Records in Geolocation Table

Total records: 1,000,163  
Distinct records: 720,291  

Duplicate records: 279,872

Root Cause:
Geolocation dataset contains repeated entries for the same zip code and coordinates.

Impact:
- Increases storage unnecessarily
- Slows down joins
- Inflates aggregation if not deduplicated
- Should be cleaned before building production schema

### Issue 10: Canceled Orders with Delivery Date

6 orders have:
- order_status = 'canceled'
- order_delivered_customer_date IS NOT NULL

Impact:
- Breaks order lifecycle logic
- Can distort cancellation and fulfillment metrics
- Indicates inconsistent status updates in transaction system

### Issue 11: Column Naming Inconsistency

products_raw contains misspelled columns:
- product_name_lenght
- product_description_lenght

Impact:
- Causes query errors
- Requires careful mapping during schema design
- Should be corrected in production schema

### Issue 12: Invalid Zero Datetime in order_approved_at

Zero-datetime values were found in order_approved_at column.
Converted to NULL during cleaning.

Impact:
- Would break strict-mode production inserts
- Affects approval time analytics

### Issue 13: review_id Not Unique

review_id is not unique in raw dataset.
Composite key (review_id, order_id) required for uniqueness.

Impact:
- Cannot assume single-column uniqueness
- Requires composite primary key in production schema

### Issue 14: Invalid Zero Datetime in Review Timestamps

Zero-datetime values detected in:
- review_creation_date
- review_answer_timestamp

Converted to NULL during cleaning.

Impact:
- Breaks strict-mode production inserts
- Affects review response time analytics

### Check: Orphan Records

- Orders without matching customers → 0
- Order items without matching orders → 0

Conclusion:
No orphan records detected at this stage.

### Check: Duplicate Customers

Checked for duplicate customer_id values.

Result:
No duplicate customer_id records found.

Conclusion:
Primary identifier integrity is maintained in customers table.

### Check: Order Items Referencing Products

Result:
0 orphan records found.

Conclusion:
All order_items.product_id values correctly reference existing products.

### Check: Non-Positive Product Prices

Result:
0 records where price <= 0.

Conclusion:
No pricing anomalies detected in order_items table.

### Check: Reviews Referencing Orders

Result:
0 orphan review records found.

Conclusion:
All order_reviews.order_id values correctly reference existing orders.

### Cleaning Action: Geolocation Deduplication

Created geolocation_clean table using DISTINCT.

Original rows: 1,000,163  
Cleaned rows: 720,291  

Duplicate rows removed: 279,872

### Cleaning Action: Removed Invalid Review Record

1 review record had NULL review_creation_date.
Excluded from production insert to maintain NOT NULL constraint integrity.