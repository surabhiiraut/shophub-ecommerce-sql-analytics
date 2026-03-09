## Normalization Strategy (3NF)

The production schema is designed in Third Normal Form (3NF).

1NF:
- All columns contain atomic values.
- No repeating groups.
- Every table has a defined primary key.

2NF:
- No partial dependency on composite keys.
- In order_items table, all non-key attributes depend on both order_id and order_item_id.

3NF:
- No transitive dependencies exist.
- Customer details are separated from orders.
- Seller details are separated from order_items.
- Product attributes are stored only in products table.
- Payment and review data are isolated in separate entity tables.

This ensures:
- Reduced redundancy
- Improved data integrity
- Better update consistency

## ERD Overview

The ERD represents a normalized 3NF schema centered around the orders entity.

- Customers place orders.
- Orders contain multiple order_items.
- Order_items link products and sellers.
- Orders are associated with payments and reviews.
- Geolocation is maintained as an independent reference dataset.

The design eliminates redundancy and ensures referential integrity through primary and foreign key constraints.

### Duplicate Customer Analysis

Duplicate analysis was performed on both customer_id and customer_unique_id.

Findings:
- No duplicate customer_id values were found (Primary Key integrity maintained).
- 2997 customer_unique_id values appeared multiple times.

This is expected behavior, as customer_unique_id represents real-world customers who may place multiple orders. Each order generates a new customer_id.

Therefore, no data cleaning was required.

## Q6 – Transaction Control Demonstration

Two scenarios were executed:

1. Successful transaction followed by COMMIT — data persisted.
2. Failed transaction due to primary key violation followed by ROLLBACK — no data persisted.

This demonstrates atomicity and transaction control in MySQL.

## Q7 – Customer Location Inconsistency

Analysis was performed to detect customers (customer_unique_id) associated with multiple cities or states.

Result:
- 122 customers were found with inconsistent location information.

Possible reasons:
- Customers changing address over time
- Multiple shipping addresses
- Data inconsistencies in source systems

These cases were flagged as potential data quality red flags but not removed, as they may represent legitimate behavioral patterns.

## Q8 – Orphan Record Detection

Two orphan checks were performed:

1. order_items referencing non-existent orders
2. order_items referencing non-existent products

Result:
- 0 orphan records found in both checks.

This confirms referential integrity is successfully enforced in the production schema.

## Q9 – Customers Without Orders

Analysis was performed to identify customers without corresponding orders.

Result:
- 0 customers found.

The dataset creates customer records only when an order exists, hence no conversion funnel leakage was detected.

## Q10 – Payment Reconciliation Analysis

576 orders (~0.5% of total) showed differences between calculated order totals and recorded payment totals.

Difference breakdown:
- 316 orders: Rounding noise (< 0.05)
- 88 orders: Small differences (< 5)
- 164 orders: Medium differences (5–50)
- 8 orders: Large differences (> 50)

Most discrepancies are attributable to rounding or minor adjustments.
Only 8 orders showed significant mismatches and may require further investigation.

No systematic fraud pattern was detected.

# Part C – Complex Aggregations

## Q11 – Monthly Revenue and MoM Growth

Monthly revenue was calculated by grouping orders by purchase month and summing `payment_value`.

Month-over-Month growth was calculated using the `LAG()` window function to compare each month's revenue with the previous month.

The first month returns NULL for growth because no prior month exists.

---

## Q12 – Top Products by Category

Revenue per product was calculated using joins between:

- products
- order_items
- order_payments

Products were ranked within each category using `DENSE_RANK()`.  
The top 10 products by revenue in each category were returned.

---

## Q13 – Customer Lifetime Value (CLV)

Customer Lifetime Value was calculated as:

`SUM(payment_value)` per `customer_unique_id`.

Customers were categorized into three segments:

- Bronze
- Silver
- Gold

This segmentation helps identify high-value customers.

---

## Q14 – Sales Report Using ROLLUP

A hierarchical sales report was generated using `ROLLUP`.

The report produced:

- daily totals
- monthly totals
- overall totals

This allows multiple levels of aggregation within a single query.

---

## Q15 – Seasonal Category Patterns

Sales were grouped by month and product category to identify seasonal demand patterns.

The analysis showed that certain categories perform better in specific months, indicating seasonal purchasing behavior.

---

# Part D – Mastering Joins

## Q16 – Customer 360 View

A comprehensive customer view was created by joining:

- customers
- orders
- order_items
- products
- reviews
- payments

This provides a complete picture of each customer's activity and purchasing behavior.

---

## Q17 – Electronics Customers Who Never Bought Books

Customers who purchased products from the electronics category but never purchased books were identified.

Result:
**764 customers** matched this condition.

This group represents potential cross-selling opportunities.

---

## Q18 – Seller Best-Selling Products

Seller revenue was analyzed to determine the highest-selling product for each seller within each category.

Window functions were used to rank products by revenue.

---

## Q19 – Market Basket Analysis

Products frequently purchased together were identified using a self-join on `order_items`.

Result:
**94 product pairs** were found to occur frequently in the same order.

This analysis can support recommendation systems and bundle promotions.

---

## Q20 – Shipping Delay Analysis

Orders were analyzed where the actual delivery date exceeded the expected delivery date.

Customer, seller, and delay duration were reported for delayed shipments.

This helps identify logistics inefficiencies.

---

# Part E – Subqueries and CTEs

## Q21 – Customers Above State Average Spending

Customer spending was compared against the average spending within their state using a correlated subquery.

Result:
**29,276 customers** spent more than the average in their state.

---

## Q22 – Second Highest Revenue Product per Category

Products were ranked by revenue within each category using `DENSE_RANK()`.

The second highest revenue-generating product per category was returned.

Result:
**72 categories** had a valid second-ranked product.

---

## Q23 – Recursive Category Hierarchy

The dataset does not contain hierarchical category relationships.

Therefore a true recursive hierarchy could not be constructed.  
A conceptual recursive CTE example was implemented for demonstration.

---

## Q24 – Customers With Consecutive Purchase Months

Customers who made purchases in **three or more consecutive months** were identified using window functions and CTE logic.

Result:
**13 customers** matched this condition.  
Maximum streak observed: **7 months**.

---

# Part F – Advanced Window Functions

## Q25 – 7-Day Moving Average of Orders

Daily order counts were calculated and a 7-day moving average was computed using a window frame.

This smooths daily fluctuations and highlights order trends.

---

## Q26 – Gap Between Customer Orders

The `LAG()` function was used to compute the number of days between consecutive orders for each customer.

Result:
**3345 repeat order gaps** were identified.  
Maximum gap observed: **312 days**.

---

## Q27 – Top Sellers by State

Seller revenue was aggregated and ranked within each state using the `RANK()` window function.

The top 3 sellers per state were returned.

Result:
**57 rows** were returned because some states contain fewer than three sellers.

---

## Q28 – Running Revenue Total

Daily revenue was calculated and a cumulative running total was generated using window functions.

Total dataset revenue:

**16,008,872.12**

The final cumulative total matches the dataset revenue, confirming correctness.

---

# Part G – Stored Procedures and Optimization

## Q29 – Dynamic Discount Stored Procedure

A stored procedure was created to apply discount rules:

- First order → 15%
- Order value > 500 → 10%
- 5+ previous orders → 5%

`customer_unique_id` was used to correctly track repeat customers.

Testing confirmed the correct discount logic for different scenarios.

---

## Q30 – Query Optimization

Three complex queries were analyzed using `EXPLAIN ANALYZE`.

Indexes were added to improve performance:

orders(customer_id)  
order_payments(order_id)  
order_items(order_id, product_id)  
order_items(seller_id, order_id)

Performance improvements:

| Query | Before | After |
|------|------|------|
| Customer 360 | ~2479 ms | ~1988 ms |
| Market Basket | ~1988 ms | ~856 ms |
| Seller Ranking | ~2536 ms | ~1669 ms |

Indexes significantly reduced query execution time, especially for the market basket analysis.