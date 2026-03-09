# ShopHub Data Dictionary

This document defines the structure and meaning of each column in the production database schema.

---

## 1. customers

| Column | Data Type | Description |
|--------|-----------|-------------|
| customer_id | VARCHAR | Unique identifier for each order-level customer record (Primary Key) |
| customer_unique_id | VARCHAR | Persistent real-world customer identifier |
| customer_zip_code_prefix | INT | ZIP code prefix of customer location |
| customer_city | VARCHAR | City of customer |
| customer_state | CHAR(2) | State of customer |

---

## 2. sellers

| Column | Data Type | Description |
|--------|-----------|-------------|
| seller_id | VARCHAR | Unique seller identifier (Primary Key) |
| seller_zip_code_prefix | INT | ZIP code prefix of seller location |
| seller_city | VARCHAR | City of seller |
| seller_state | CHAR(2) | State of seller |

---

## 3. products

| Column | Data Type | Description |
|--------|-----------|-------------|
| product_id | VARCHAR | Unique product identifier (Primary Key) |
| product_category_name | VARCHAR | Product category name |
| product_name_length | INT | Length of product name (character count) |
| product_description_length | INT | Length of product description |
| product_photos_qty | INT | Number of product photos available |
| product_weight_g | INT | Product weight in grams |
| product_length_cm | INT | Product length in centimeters |
| product_height_cm | INT | Product height in centimeters |
| product_width_cm | INT | Product width in centimeters |

---

## 4. orders

| Column | Data Type | Description |
|--------|-----------|-------------|
| order_id | VARCHAR | Unique order identifier (Primary Key) |
| customer_id | VARCHAR | Foreign key referencing customers.customer_id |
| order_status | VARCHAR | Current order status (e.g., delivered, shipped, invoiced) |
| order_purchase_timestamp | DATETIME | Timestamp when order was placed |
| order_approved_at | DATETIME | Timestamp when order was approved |
| order_delivered_carrier_date | DATETIME | Timestamp when order was handed to carrier |
| order_delivered_customer_date | DATETIME | Timestamp when order was delivered to customer |
| order_estimated_delivery_date | DATETIME | Estimated delivery date |

---

## 5. order_items

| Column | Data Type | Description |
|--------|-----------|-------------|
| order_id | VARCHAR | Foreign key referencing orders.order_id |
| order_item_id | INT | Sequential item number within order |
| product_id | VARCHAR | Foreign key referencing products.product_id |
| seller_id | VARCHAR | Foreign key referencing sellers.seller_id |
| shipping_limit_date | DATETIME | Deadline for seller to ship the product |
| price | DECIMAL | Price of the product |
| freight_value | DECIMAL | Shipping cost charged for the item |

Primary Key: (order_id, order_item_id)

---

## 6. order_payments

| Column | Data Type | Description |
|--------|-----------|-------------|
| order_id | VARCHAR | Foreign key referencing orders.order_id |
| payment_sequential | INT | Sequential number for payment installment |
| payment_type | VARCHAR | Payment method (credit_card, boleto, etc.) |
| payment_installments | INT | Number of installments used |
| payment_value | DECIMAL | Payment amount |

Primary Key: (order_id, payment_sequential)

---

## 7. order_reviews

| Column | Data Type | Description |
|--------|-----------|-------------|
| review_id | VARCHAR | Unique review identifier (Primary Key) |
| order_id | VARCHAR | Foreign key referencing orders.order_id |
| review_score | INT | Rating score given by customer (1–5) |
| review_comment_title | VARCHAR | Short title of review |
| review_comment_message | TEXT | Detailed review comment |
| review_creation_date | DATETIME | Timestamp when review was created |
| review_answer_timestamp | DATETIME | Timestamp when review was answered |

---

## 8. geolocation

| Column | Data Type | Description |
|--------|-----------|-------------|
| geolocation_zip_code_prefix | INT | ZIP code prefix |
| geolocation_lat | DECIMAL | Latitude coordinate |
| geolocation_lng | DECIMAL | Longitude coordinate |
| geolocation_city | VARCHAR | City name |
| geolocation_state | CHAR(2) | State code |

Note: Geolocation table is maintained as an independent reference dataset.
