 #E-COMMERCE DATA ANALYSIS PROJECT USING MYSQL
 #Author: Harpreet Kaur

-- =============================================================================================
-- SECTION 1: CUSTOMER DATA CLEANING AND STANDARDIZATION
-- =============================================================================================

-- Create a clean version of customer data by trimming whitespaces and removing duplicates
CREATE TABLE clean_customers AS
SELECT DISTINCT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_city) AS customer_city,
    TRIM(customer_state) AS customer_state,
    customer_zip_code_prefix
FROM customers
WHERE customer_id IS NOT NULL;

-- Review the cleaned data
SELECT * FROM ecommerce.clean_customers;

-- Inspect table structure
DESCRIBE clean_customers;

-- Verify uniqueness of customer_id
SELECT COUNT(*) AS Total_Records, COUNT(DISTINCT(customer_id)) AS Unique_Customers FROM customers;
-- Primary Key Confirmed: 99,441 unique customer IDs

-- Define primary key constraint on customer_id
ALTER TABLE clean_customers
MODIFY customer_id VARCHAR(50) NOT NULL,
ADD PRIMARY KEY (customer_id);

-- Confirm structure after modification
DESCRIBE clean_customers;

-- Standardize case formats for consistency across city and state columns
SET SQL_SAFE_UPDATES = 0;
UPDATE customers
SET 
    customer_state = UPPER(customer_state),
    customer_city  = LOWER(customer_city);
SET SQL_SAFE_UPDATES = 1;

-- Analyze customer distribution by state
SELECT customer_state, COUNT(*) AS Total_Customers
FROM customers
GROUP BY customer_state
ORDER BY COUNT(*) DESC;
-- Top Customer States: SP, RJ AND MG

-- =============================================================================================
-- SECTION 2:  ORDER ITEMS ANALYSIS
-- =============================================================================================

SELECT * FROM order_items;

-- Check for unique identifiers across key dimensions
SELECT 
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT(product_id)) AS Unique_Products,
    COUNT(DISTINCT(seller_id)) AS Unique_Sellers,
    COUNT(DISTINCT(order_id)) AS Unique_Orders
FROM order_items;
-- order_id = 98,666 | product_id = 32,951 | seller_id = 3,095
-- No unique primary key identified for order_items table

DESCRIBE order_items;

-- =============================================================================================
--  SECTION 3:  ORDER PAYMENTS ANALYSIS
-- =============================================================================================

SELECT * FROM order_payments;
DESCRIBE order_payments;

-- Validate for missing or null values
SELECT * 
FROM order_payments 
WHERE order_id IS NULL OR TRIM(order_id) = '' 
   OR payment_sequential IS NULL OR TRIM(payment_sequential) = '' 
   OR payment_type IS NULL OR TRIM(payment_type) = '' 
   OR payment_installments IS NULL OR TRIM(payment_installments) = '' 
   OR payment_value IS NULL OR TRIM(payment_value) = '';
-- No blank or null values found

-- Check for record and unique order counts
SELECT COUNT(*) AS Total_Rows, COUNT(DISTINCT(order_id)) AS Unique_Orders FROM order_payments;
--  order_payments has 103,886 rows vs 99,440 unique order_ids (duplicates exist)

-- Identify order IDs present in payments but missing in order_items
SELECT p.order_id
FROM order_payments AS p
LEFT JOIN order_items AS i ON p.order_id = i.order_id
WHERE i.order_id IS NULL;

-- Payment sequential patterns
SELECT DISTINCT(payment_sequential) FROM order_payments ORDER BY payment_sequential;
-- Total 29 sequential payment identifiers observed

-- Payment type distribution
SELECT DISTINCT(payment_type) FROM order_payments;
SELECT payment_type, COUNT(*) AS Payment_Count
FROM order_payments
GROUP BY payment_type
ORDER BY COUNT(*) DESC;
--  Most common payment types: Credit Card and UPI

-- Payment installments overview
SELECT DISTINCT(payment_installments) FROM order_payments ORDER BY payment_installments;
-- Range: 0–24 installments

-- Payment value summary
SELECT 
    MIN(payment_value) AS Min_Payment, 
    MAX(payment_value) AS Max_Payment, 
    AVG(payment_value) AS Avg_Payment
FROM order_payments;
-- Min = 0 | Max = 13,664 | Avg = 154


-- =============================================================================================
-- SECTION 4:  ORDERS ANALYSIS
-- =============================================================================================

SELECT * FROM orders;

-- Check for NULL values
SELECT *
FROM orders
WHERE order_status IS NULL OR TRIM(order_status) = ''
   OR order_purchase_timestamp IS NULL
   OR order_approved_at IS NULL
   OR order_delivered_carrier_date IS NULL
   OR order_delivered_customer_date IS NULL
   OR order_estimated_delivery_date IS NULL;

-- Order uniqueness validation
SELECT COUNT(*) AS Total_Orders, COUNT(DISTINCT(order_id)) AS Unique_Orders, COUNT(DISTINCT(customer_id)) AS Unique_Customers
FROM orders;
-- order_id = 99,441 | customer_id = 99,441 (1:1 relationship, suitable PK/FK pair)

DESCRIBE orders;

-- Review order status categories
SELECT DISTINCT(order_status) FROM orders;
-- 8 order statuses found:
-- Delivered, Invoiced (Sales)
-- Shipped, Processing, Approved, Created (Pipeline)
-- Canceled, Unavailable (Sales Lost/Returns)

-- Identify orders with missing payment values but marked delivered/invoiced
SELECT *
FROM orders AS o
LEFT JOIN order_items AS i ON o.order_id = i.order_id
LEFT JOIN order_payments AS p ON i.order_id = p.order_id 
WHERE order_status IN ('delivered', 'invoiced') AND payment_value IS NULL;
--  To be flagged to Finance Team

-- =============================================================================================
--  SECTION 5:  SALES AND PAYMENT RECONCILIATION
-- =============================================================================================

-- Total Sales vs Payments Received (Delivered/Invoiced)
WITH a AS (
    SELECT *
    FROM orders AS o
    LEFT JOIN order_items AS i USING(order_id)
    LEFT JOIN order_payments AS p USING(order_id)
    WHERE order_status IN ('delivered', 'invoiced')
)
SELECT 
    YEAR(order_purchase_timestamp) AS Year,
    SUM(freight_value + price) AS Total_Sales,
    SUM(payment_value) AS Total_Payment_Received
FROM a
GROUP BY YEAR(order_purchase_timestamp);
--  Total Sales: ₹16,184,784 | Payments Received: ₹19,858,571 (Unearned Revenue Present)

-- Reconciliation analysis by order_id
WITH b AS (
    WITH a AS (
        SELECT order_id, order_status,
               SUM(freight_value) AS total_freight,
               SUM(price) AS total_price,
               SUM(freight_value + price) AS total_order_amount,
               SUM(payment_value) AS total_payment,
               IF(SUM(freight_value + price) = SUM(payment_value), 'yes', 
                  SUM(freight_value + price) - SUM(payment_value)) AS Reconciled
        FROM orders
        LEFT JOIN order_payments USING(order_id)
        LEFT JOIN order_items USING(order_id)
        WHERE order_status IN ('delivered','invoiced')
        GROUP BY order_id
    )
    SELECT * FROM a WHERE Reconciled <> 'yes'
)
SELECT ROUND(SUM(Reconciled),2) AS Reconciliation_Difference FROM b;
--  Reconciliation Difference: ₹3,673,781.44 — flagged for finance review

-- =============================================================================================
--  SECTION 6:  PIPELINE AND LOST SALES ANALYSIS
-- =============================================================================================

-- Pipeline Orders (shipped, processing, approved, created)
WITH a AS (
    SELECT o.order_id, o.order_status, YEAR(order_purchase_timestamp) AS year,
           SUM(i.price + i.freight_value) AS total_order_amount,
           SUM(p.payment_value) AS total_payment,
           IF(SUM(i.price + i.freight_value) = SUM(p.payment_value),'yes',
              SUM(i.price + i.freight_value)-SUM(p.payment_value)) AS Reconciled
    FROM orders AS o
    LEFT JOIN order_items AS i USING(order_id)
    LEFT JOIN order_payments AS p USING(order_id)
    WHERE order_status IN ('shipped', 'processing', 'approved', 'created')
      AND payment_value IS NOT NULL 
    GROUP BY o.order_id
)
SELECT year, 
       SUM(total_order_amount) AS Total_Pipeline_Sales, 
       SUM(total_payment) AS Unearned_Revenue
FROM a 
GROUP BY year ORDER BY year DESC;
-- Pipeline Sales: ₹2,767,198.52 | Unearned Revenue: ₹298,519.31


-- Lost Sales
WITH a AS (
    SELECT o.order_id, o.order_status, YEAR(order_purchase_timestamp) AS year,
           SUM(i.price + i.freight_value) AS total_order_amount,
           SUM(p.payment_value) AS total_payment,
           IF(SUM(i.price + i.freight_value) = SUM(p.payment_value),'yes',
              SUM(i.price + i.freight_value)-SUM(p.payment_value)) AS Reconciled
    FROM orders AS o
    LEFT JOIN order_items AS i USING(order_id)
    LEFT JOIN order_payments AS p USING(order_id)
    WHERE order_status IN ('canceled', 'unavailable')
      AND payment_value IS NOT NULL 
    GROUP BY o.order_id
)
SELECT year, 
       SUM(total_order_amount) AS Total_Sales_Lost, 
       SUM(total_payment) AS Total_Refund
FROM a 
GROUP BY year ORDER BY year DESC;
--  Sales Lost: ₹1,14,704

-- =============================================================================================
-- SECTION 7:  DELIVERY PERFORMANCE ANALYSIS
-- =============================================================================================

-- Delivery Time & Status Categorization (On Time, Early, Delayed)
SELECT order_id, 
       DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) AS Delivery_Time,
       CASE 
            WHEN DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) = 0 THEN 'On Time'
            WHEN DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) > 0 THEN 'Early'
            WHEN DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) < 0 THEN 'Delayed'
       END AS Delivery_Status
FROM orders 
WHERE order_status = 'delivered';

-- Average Delivery Time & Deviation by Year
SELECT 
    YEAR(order_purchase_timestamp) AS Year,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 2) AS Avg_Delivery_Days,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date)), 2) AS Avg_Deviation_Days
FROM orders
WHERE order_status = 'delivered'
GROUP BY year
ORDER BY year DESC;
-- Average Delivery: 12 days | Completed Early on Average

-- =============================================================================================
--  SECTION 8: PRODUCT AND SELLER PERFORMANCE
-- =============================================================================================

-- Product Table Review
SELECT * FROM products;
DESCRIBE products;

SELECT COUNT(*) AS Total_Products, COUNT(DISTINCT(product_id)) AS Unique_Product_IDs FROM products;

-- Joined dataset for product insights
WITH a AS (
    SELECT * 
    FROM products
    LEFT JOIN order_items USING(product_id)
    LEFT JOIN order_payments USING(order_id)
    LEFT JOIN orders USING(order_id)
)
SELECT COUNT(*) AS Total_Records, 
       COUNT(DISTINCT(seller_id)) AS Unique_Sellers,
       COUNT(DISTINCT(product_id)) AS Unique_Products,
       COUNT(DISTINCT(order_id)) AS Unique_Orders
FROM a;

-- Product Category Analysis
WITH a AS (
    SELECT * 
    FROM products
    LEFT JOIN order_items USING(product_id)
    LEFT JOIN order_payments USING(order_id)
    LEFT JOIN orders USING(order_id)
    WHERE TRIM(product_category) <> '' AND product_category IS NOT NULL
)
SELECT 
    product_category,
    COUNT(product_category) AS Total_Quantity,
    SUM(price + freight_value) AS Total_Amount
FROM a 
GROUP BY product_category 
ORDER BY COUNT(product_category) DESC;
-- Top Categories: Bed table Bath, Health Beauty, Sports Leisure, Furniture Decoration, Computer Accessories

-- =============================================================================================
-- SECTION 9: SELLER ANALYSIS
-- =============================================================================================

SELECT * FROM sellers;
DESCRIBE sellers;

-- Seller Performance by State
WITH a AS (
    SELECT * 
    FROM sellers
    LEFT JOIN order_items USING(seller_id)
    LEFT JOIN orders USING(order_id)
)
SELECT seller_state, 
       SUM(price + freight_value) AS Total_Order_Value
FROM a 
GROUP BY seller_state 
ORDER BY SUM(price + freight_value) DESC;
-- High-performing seller regions align with top customer states

-- **********************************************************************************************