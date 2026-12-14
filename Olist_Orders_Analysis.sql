-- PROJECT: OLIST E-COMMERCE DATA ANALYSIS
-- DATABASE: olist_analytics


-- SECTION 1: DATABASE SETUP AND ORDER DATA IMPORT
USE olist_analytics;

-- QUERY 1: Check Total Number of Order
SELECT COUNT(*) AS total_orders
FROM olist_orders_dataset;


-- QUERY 2: Check Secure File Import Location
SHOW VARIABLES LIKE 'secure_file_priv';



-- QUERY 3: Import Orders CSV into MySQL
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE olist_orders_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    @approved,
    @carrier,
    @delivered,
    order_estimated_delivery_date
)
SET
    order_approved_at = NULLIF(@approved, ''),
    order_delivered_carrier_date = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, '');
    
    -- SECTION 2: ORDER DATA EXPLORATION
   -- QUERY 4: Verify Total Imported Orders 
    SELECT COUNT(*) AS total_orders
FROM olist_orders_dataset;


-- QUERY 5: View First 10 Order Records
SELECT *
FROM olist_orders_dataset
LIMIT 10;


-- QUERY 6: Check Orders Table Structure
DESCRIBE olist_orders_dataset;


-- SECTION 3: ORDER STATUS ANALYSIS
-- QUERY 7: Order Status Distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY total_orders DESC;



-- QUERY 8: Order Status Percentage
-- Keep your existing percentage query here.
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM olist_orders_dataset),
        2
    ) AS percentage
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY total_orders DESC;


-- SECTION 4: TIME-BASED ORDER ANALYSIS

-- QUERY 9: Monthly Order Trend
-- Keep your existing monthly query here.
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders
FROM olist_orders_dataset
GROUP BY order_month
ORDER BY order_month;



-- QUERY 10: Orders by Purchase Hour
-- Keep your existing purchase-hour query here
SELECT
    HOUR(order_purchase_timestamp) AS purchase_hour,
    COUNT(*) AS total_orders
FROM olist_orders_dataset
GROUP BY purchase_hour
ORDER BY total_orders DESC;



-- SECTION 5: ORDER DATA QUALITY ANALYSIS

-- QUERY 11: Missing Values Analysis
-- Keep your existing missing-values query here.
SELECT
    COUNT(*) AS total_rows,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_date,
    SUM(order_approved_at IS NULL) AS missing_approval_date,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date,
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM olist_orders_dataset;


-- SECTION 6: CUSTOMER DATA IMPORT

-- QUERY 12: Create Customer Table
CREATE TABLE olist_customers_dataset (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);


-- QUERY 13: Check Customer Table Structure

DESCRIBE olist_customers_dataset;

-- QUERY 14: Import Customer CSV
-- Keep your existing customer LOAD DATA INFILE query here.

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_customers_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


-- QUERY 15: Verify Customer Records

SELECT COUNT(*) FROM olist_customers_dataset;


-- QUERY 16: Customer Distribution by State

SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM olist_customers_dataset
GROUP BY customer_state
ORDER BY total_customers DESC;


-- QUERY 17: Top 10 Cities by Customer Count

SELECT
    customer_city,
    COUNT(*) AS total_customers
FROM olist_customers_dataset
GROUP BY customer_city
ORDER BY total_customers DESC
LIMIT 10;



-- QUERY 18: Duplicate Customer ID Check

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM olist_customers_dataset
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- QUERY 19: Identify Repeat Customers

SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders
FROM olist_customers_dataset c
JOIN olist_orders_dataset o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;

-- QUERY 20: Total Number of Repeat Customers

SELECT COUNT(*) AS repeat_customers
FROM (
    SELECT c.customer_unique_id
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
    HAVING COUNT(o.order_id) > 1
) AS repeat_customer_list;



-- QUERY 21: Customer Purchase Frequency

SELECT
    CASE
        WHEN order_count = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS order_count
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_orders
GROUP BY customer_type;

-- ==========================================
-- SECTION 7: ORDER ITEMS ANALYSIS
-- ==========================================

-- QUERY 22: Create Order Items Table

USE olist_analytics;

CREATE TABLE olist_order_items_dataset (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

-- QUERY 23: Check Order Items Table Structure

DESCRIBE olist_order_items_dataset;


-- QUERY 24: Import Order Items Dataset

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE olist_order_items_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- QUERY 25: Count Total Order Items

SELECT COUNT(*) AS total_order_items
FROM olist_order_items_dataset

-- QUERY 24: Import Order Items Dataset

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE olist_order_items_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_order_items
FROM olist_order_items_dataset;


SELECT *
FROM olist_order_items_dataset
LIMIT 5;



SELECT COUNT(*) FROM olist_order_items_dataset;


USE olist_analytics;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE olist_order_items_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


SELECT COUNT(*) AS total_rows
FROM olist_order_items_dataset;

SELECT
    COUNT(*) AS total_order_items,
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(AVG(price), 2) AS average_item_price,
    ROUND(SUM(freight_value), 2) AS total_freight
FROM olist_order_items_dataset;



-- QUERY 26: Top 10 orders by item revenue

SELECT
    order_id,
    ROUND(SUM(price), 2) AS order_revenue
FROM olist_order_items_dataset
GROUP BY order_id
ORDER BY order_revenue DESC
LIMIT 10;


-- QUERY 27: Top 10 sellers by revenue

SELECT
    seller_id,
    COUNT(*) AS items_sold,
    ROUND(SUM(price), 2) AS total_revenue
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;


-- QUERY 28: Average freight cost by seller

SELECT
    seller_id,
    COUNT(*) AS total_items,
    ROUND(AVG(freight_value), 2) AS average_freight,
    ROUND(SUM(freight_value), 2) AS total_freight
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY average_freight DESC
LIMIT 10;


-- QUERY 29: Order value distribution

SELECT
    CASE
        WHEN order_total < 100 THEN 'Below 100'
        WHEN order_total BETWEEN 100 AND 500 THEN '100-500'
        WHEN order_total BETWEEN 501 AND 1000 THEN '501-1000'
        ELSE 'Above 1000'
    END AS order_value_range,
    COUNT(*) AS number_of_orders
FROM (
    SELECT
        order_id,
        SUM(price) AS order_total
    FROM olist_order_items_dataset
    GROUP BY order_id
) AS order_summary
GROUP BY order_value_range
ORDER BY number_of_orders DESC;


-- QUERY 30: Monthly revenue analysis

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM olist_order_items_dataset oi
JOIN olist_orders_dataset o
    ON oi.order_id = o.order_id
GROUP BY order_month
ORDER BY order_month;


-- QUERY 31: Check duplicate order IDs

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows
FROM olist_orders_dataset;


-- QUERY 32: Verify unique order records

SELECT COUNT(*) AS unique_order_records
FROM (
    SELECT DISTINCT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp,
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date,
        order_estimated_delivery_date
    FROM olist_orders_dataset
) AS clean_orders;-- QUERY 33: Create clean orders table

CREATE TABLE olist_orders_clean AS
SELECT DISTINCT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM olist_orders_dataset;

SELECT COUNT(*) AS clean_order_count
FROM olist_orders_clean;

-- QUERY 35: Correct monthly revenue analysis

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM olist_order_items_dataset oi
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
GROUP BY order_month
ORDER BY order_month;


-- QUERY 36: Average order value

SELECT
    ROUND(SUM(oi.price) / COUNT(DISTINCT oi.order_id), 2)
        AS average_order_value,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist_order_items_dataset oi
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id;
    
    
    -- QUERY 37: Revenue by order status

SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist_orders_clean o
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
GROUP BY o.order_status
ORDER BY total_revenue DESC;


-- QUERY 38: Freight cost percentage by order

SELECT
    CASE
        WHEN freight_percentage < 5 THEN 'Below 5%'
        WHEN freight_percentage BETWEEN 5 AND 10 THEN '5%-10%'
        WHEN freight_percentage BETWEEN 10 AND 20 THEN '10%-20%'
        ELSE 'Above 20%'
    END AS freight_cost_range,
    COUNT(*) AS total_items
FROM (
    SELECT
        CASE
            WHEN SUM(price) = 0 THEN 0
            ELSE SUM(freight_value) / SUM(price) * 100
        END AS freight_percentage
    FROM olist_order_items_dataset
    GROUP BY order_id
) AS order_freight
GROUP BY freight_cost_range
ORDER BY total_items DESC;

-- QUERY 39: Create payments table

CREATE TABLE olist_order_payments_dataset (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

DESCRIBE olist_order_payments_dataset;


-- QUERY 41: Import payments dataset

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE olist_order_payments_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_payment_records

-- QUERY 43: Payment method distribution

SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payment DESC;


-- QUERY 44: Installment payment analysis

SELECT
    payment_installments,
    COUNT(*) AS total_transactions,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM olist_order_payments_dataset
WHERE payment_type = 'credit_card'
GROUP BY payment_installments
ORDER BY payment_installments;



-- QUERY 45: Average payment by order

SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(order_payment), 2) AS average_order_payment,
    ROUND(MAX(order_payment), 2) AS highest_order_payment,
    ROUND(MIN(order_payment), 2) AS lowest_order_payment
FROM (
    SELECT
        order_id,
        SUM(payment_value) AS order_payment
    FROM olist_order_payments_dataset
    GROUP BY order_id
) AS payment_summary;


-- QUERY 46: Payment value distribution

SELECT
    CASE
        WHEN order_payment < 50 THEN 'Below 50'
        WHEN order_payment BETWEEN 50 AND 100 THEN '50-100'
        WHEN order_payment BETWEEN 100 AND 500 THEN '100-500'
        WHEN order_payment BETWEEN 500 AND 1000 THEN '500-1000'
        ELSE 'Above 1000'
    END AS payment_range,
    COUNT(*) AS number_of_orders
FROM (
    SELECT
        order_id,
        SUM(payment_value) AS order_payment
    FROM olist_order_payments_dataset
    GROUP BY order_id
) AS payment_summary
GROUP BY payment_range
ORDER BY number_of_orders DESC;



-- QUERY 47: Payment method by installment preference

SELECT
    payment_type,
    payment_installments,
    COUNT(*) AS transactions,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM olist_order_payments_dataset
GROUP BY payment_type, payment_installments
ORDER BY payment_type, transactions DESC;


-- QUERY 48: Orders using multiple payment methods

SELECT
    order_id,
    COUNT(DISTINCT payment_type) AS payment_methods_used,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM olist_order_payments_dataset
GROUP BY order_id
HAVING COUNT(DISTINCT payment_type) > 1
ORDER BY total_payment DESC
LIMIT 10;


-- QUERY 49: Payment data quality check

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN payment_value = 0 THEN 1 ELSE 0 END) AS zero_payments,
    SUM(CASE WHEN payment_value IS NULL THEN 1 ELSE 0 END) AS missing_payments,
    SUM(CASE WHEN payment_installments IS NULL THEN 1 ELSE 0 END) AS missing_installments
FROM olist_order_payments_dataset;



-- QUERY 50: Create products table

CREATE TABLE olist_products_dataset (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);


DESCRIBE olist_products_dataset;



-- QUERY 52: Import products dataset

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE olist_products_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    @category,
    @name_length,
    @description_length,
    @photos_qty,
    @weight,
    @length,
    @height,
    @width
)
SET
    product_category_name = NULLIF(@category, ''),
    product_name_length = NULLIF(@name_length, ''),
    product_description_length = NULLIF(@description_length, ''),
    product_photos_qty = NULLIF(@photos_qty, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');
    
    
    -- QUERY 53: Verify total products

SELECT COUNT(*) AS total_products


-- QUERY 54: Product count by category

SELECT
    product_category_name,
    COUNT(*) AS total_products
FROM olist_products_dataset
GROUP BY product_category_name
ORDER BY total_products DESC
LIMIT 15;

-- QUERY 55: Product weight and dimension statistics

SELECT
    ROUND(AVG(product_weight_g), 2) AS avg_weight_g,
    ROUND(AVG(product_length_cm), 2) AS avg_length_cm,
    ROUND(AVG(product_height_cm), 2) AS avg_height_cm,
    ROUND(AVG(product_width_cm), 2) AS avg_width_cm,
    MAX(product_weight_g) AS max_weight_g,
    MIN(product_weight_g) AS min_weight_g
FROM olist_products_dataset;

-- QUERY 56: Product data quality check

SELECT
    COUNT(*) AS total_products,
    SUM(product_category_name IS NULL) AS missing_category,
    SUM(product_name_length IS NULL) AS missing_name_length,
    SUM(product_description_length IS NULL) AS missing_description_length,
    SUM(product_photos_qty IS NULL) AS missing_photos,
    SUM(product_weight_g IS NULL) AS missing_weight,
    SUM(product_length_cm IS NULL) AS missing_length,
    SUM(product_height_cm IS NULL) AS missing_height,
    SUM(product_width_cm IS NULL) AS missing_width
FROM olist_products_dataset;


-- QUERY 57: Create sellers table

CREATE TABLE olist_sellers_dataset (
    seller_id VARCHAR(50),
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);
DESCRIBE olist_sellers_dataset;


-- QUERY 58: Import sellers dataset

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_sellers_dataset.csv'
INTO TABLE olist_sellers_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


-- QUERY 59: Verify total sellers

SELECT COUNT(*) AS total_sellers
FROM olist_sellers_dataset;


-- QUERY 60: Check unique seller IDs

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT seller_id) AS unique_sellers
FROM olist_sellers_dataset;


-- QUERY 61: Remove duplicate seller records

CREATE TABLE olist_sellers_clean AS
SELECT DISTINCT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM olist_sellers_dataset;


-- QUERY 62: Verify clean seller count

SELECT COUNT(*) AS total_unique_sellers
FROM olist_sellers_clean;


-- QUERY 63: Seller distribution by state

SELECT
    seller_state,
    COUNT(*) AS total_sellers
FROM olist_sellers_clean
GROUP BY seller_state
ORDER BY total_sellers DESC;


-- QUERY 64: Top 15 seller cities

SELECT
    seller_city,
    seller_state,
    COUNT(*) AS total_sellers
FROM olist_sellers_clean
GROUP BY seller_city, seller_state
ORDER BY total_sellers DESC
LIMIT 15;


-- QUERY 65: Top 15 sellers by revenue

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight
FROM olist_sellers_clean s
JOIN olist_order_items_dataset oi
    ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 15;


-- QUERY 66: Seller revenue by state

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight
FROM olist_sellers_clean s
JOIN olist_order_items_dataset oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY total_revenue DESC;


-- QUERY 67: Average revenue per seller by state

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT s.seller_id), 2
    ) AS avg_revenue_per_seller
FROM olist_sellers_clean s
JOIN olist_order_items_dataset oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY avg_revenue_per_seller DESC;


-- QUERY 68: Seller performance classification


SELECT
    seller_id,
    total_revenue,
    CASE
        WHEN total_revenue >= 50000 THEN 'High Performer'
        WHEN total_revenue >= 10000 THEN 'Medium Performer'
        ELSE 'Poor Performer'
    END AS seller_category
FROM (
    SELECT
        seller_id,
        SUM(price) AS total_revenue
    FROM olist_order_items_dataset
    GROUP BY seller_id
) AS seller_revenue
ORDER BY total_revenue DESC;


-- QUERY 69: Seller Category Summary
SELECT
    seller_category,
    COUNT(*) AS total_sellers,
    ROUND(SUM(total_revenue), 2) AS category_revenue,
    ROUND(AVG(total_revenue), 2) AS average_seller_revenue
FROM (
    SELECT
        seller_id,
        SUM(price) AS total_revenue,
        CASE
            WHEN SUM(price) >= 50000 THEN 'High Performer'
            WHEN SUM(price) >= 10000 THEN 'Medium Performer'
            ELSE 'Poor Performer'
        END AS seller_category
    FROM olist_order_items_dataset
    GROUP BY seller_id
) AS seller_summary
GROUP BY seller_category
ORDER BY category_revenue DESC;

-- QUERY 70: Seller Revenue Ranking
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(AVG(price), 2) AS average_item_price
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;


-- QUERY 71: Seller Revenue Contribution
SELECT
    seller_id,
    ROUND(SUM(price), 2) AS seller_revenue,
    ROUND(
        SUM(price) * 100 /
        
        
-- QUERY 72 – Monthly Seller Revenue Trend Analysis
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT oi.seller_id) AS active_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM olist_order_items_dataset oi
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;

        (SELECT SUM(price)
         FROM olist_order_items_dataset),
        2
    ) AS revenue_percentage
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY seller_revenue DESC
LIMIT 10;


-- QUERY 73: Seller Order Contribution Analysis
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(order_item_id) AS total_items_sold,
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(AVG(price), 2) AS average_item_price
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY total_orders DESC
LIMIT 10;

-- QUERY 74: Seller Revenue per Order Analysis
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(
        SUM(price) / COUNT(DISTINCT order_id), 2
    ) AS revenue_per_order
FROM olist_order_items_dataset
GROUP BY seller_id
HAVING COUNT(DISTINCT order_id) >= 100
ORDER BY revenue_per_order DESC
LIMIT 10;


-- QUERY 75: Seller Revenue Contribution Percentage
SELECT
    seller_id,
    ROUND(SUM(price), 2) AS seller_revenue,
    ROUND(
        SUM(price) * 100 /
        (SELECT SUM(price)
         FROM olist_order_items_dataset), 2
    ) AS revenue_contribution_percentage
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY seller_revenue DESC
LIMIT 10;


-- QUERY 76: Seller Average Order Value Ranking
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(
        SUM(price) / COUNT(DISTINCT order_id), 2
    ) AS average_order_value
FROM olist_order_items_dataset
GROUP BY seller_id
HAVING COUNT(DISTINCT order_id) >= 100
ORDER BY average_order_value DESC
LIMIT 10;



-- QUERY 77: Seller Freight Cost Analysis
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS total_product_revenue,
    ROUND(SUM(freight_value), 2) AS total_freight_cost,
    ROUND(
        SUM(freight_value) * 100 / SUM(price), 2
    ) AS freight_percentage
FROM olist_order_items_dataset
GROUP BY seller_id
HAVING SUM(price) > 0
ORDER BY freight_percentage DESC
LIMIT 10;


-- QUERY 78: Seller Freight Efficiency Analysis
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS product_revenue,
    ROUND(SUM(freight_value), 2) AS freight_cost,
    ROUND(
        SUM(freight_value) * 100 / SUM(price), 2
    ) AS freight_percentage
FROM olist_order_items_dataset
GROUP BY seller_id
HAVING COUNT(DISTINCT order_id) >= 100
   AND SUM(price) > 0
ORDER BY freight_percentage DESC
LIMIT 10;


-- QUERY 79: Most Freight-Efficient Sellers
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS product_revenue,
    ROUND(SUM(freight_value), 2) AS freight_cost,
    ROUND(
        SUM(freight_value) * 100 / SUM(price), 2
    ) AS freight_percentage
FROM olist_order_items_dataset
GROUP BY seller_id
HAVING COUNT(DISTINCT order_id) >= 100
   AND SUM(price) > 0
ORDER BY freight_percentage ASC
LIMIT 10;


-- QUERY 80: Seller Delivery Performance Analysis
SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(DISTINCT
        CASE
            WHEN o.order_status = 'delivered'
            THEN oi.order_id
        END
    ) AS delivered_orders,
    COUNT(DISTINCT
        CASE
            WHEN o.order_status <> 'delivered'
            THEN oi.order_id
        END
    ) AS non_delivered_orders,
    ROUND(
        COUNT(DISTINCT
            CASE WHEN o.order_status = 'delivered'
            THEN oi.order_id END
        ) * 100.0 / COUNT(DISTINCT oi.order_id),
        2
    ) AS delivery_percentage
FROM olist_order_items_dataset oi
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT oi.order_id) >= 100
ORDER BY delivery_percentage DESC
LIMIT 10;

-- QUERY 81: Seller Late Delivery Analysis
SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS late_delivered_orders,
    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN o.order_id
            END
        ) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage
FROM olist_order_items_dataset oi
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY late_delivery_percentage DESC
LIMIT 10;

-- QUERY 82: Seller Average Delivery Time Analysis
SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ), 2
    ) AS average_delivery_days
FROM olist_order_items_dataset oi
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY average_delivery_days ASC
LIMIT 10;

-- QUERY 83: Seller Customer Review Score Analysis
SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(DISTINCT r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM olist_order_items_dataset oi
JOIN olist_order_reviews_dataset r
    ON oi.order_id = r.order_id
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT oi.order_id) >= 50
ORDER BY average_review_score DESC
LIMIT 10;


-- QUERY 82B
SHOW TABLES LIKE 'olist_order_reviews_dataset';

-- QUERY 82C
DESCRIBE olist_order_reviews_dataset;

CREATE TABLE olist_order_reviews_dataset (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);

-- QUERY 83C: Import Reviews Dataset
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE olist_order_reviews_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);


-- QUERY 83D: Temporarily Fix Date Column Types
ALTER TABLE olist_order_reviews_dataset
MODIFY review_creation_date VARCHAR(50),
MODIFY review_answer_timestamp VARCHAR(50);

-- QUERY 83E: Clear Any Partially Imported Records
TRUNCATE TABLE olist_order_reviews_dataset;

-- QUERY 83E: Clear Reviews Table
TRUNCATE TABLE olist_order_reviews_dataset;

-- QUERY 83F: Reimport Reviews Dataset
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE olist_order_reviews_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    @creation_date,
    @answer_timestamp
)
SET
    review_creation_date = NULLIF(@creation_date, ''),
    review_answer_timestamp = NULLIF(@answer_timestamp, '');


-- QUERY 83G: Clear Reviews Table Again
TRUNCATE TABLE olist_order_reviews_dataset;

-- QUERY 83H: Corrected Reviews CSV Import
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE olist_order_reviews_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);


-- QUERY 84: Verify Reviews Dataset
SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_id) AS unique_reviews,
    AVG(review_score) AS average_review_score,
    MIN(review_score) AS lowest_score,
    MAX(review_score) AS highest_score
FROM olist_order_reviews_dataset;


-- QUERY 85 – Customer Review Score Distribution
SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM olist_order_reviews_dataset),
        2
    ) AS percentage
FROM olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score DESC;

-- QUERY 86 – Average Customer Rating by Seller
SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(r.order_id) AS reviewed_orders,
    ROUND(AVG(r.avg_review_score), 2) AS average_review_score
FROM olist_order_items_dataset oi
JOIN (
    SELECT
        order_id,
        AVG(review_score) AS avg_review_score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
) r
    ON oi.order_id = r.order_id
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT oi.order_id) >= 50
ORDER BY average_review_score DESC
LIMIT 10;

-- QUERY 87 – Lowest-Rated Sellers
SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(r.order_id) AS reviewed_orders,
    ROUND(AVG(r.avg_review_score), 2) AS average_review_score
FROM olist_order_items_dataset oi
JOIN (
    SELECT
        order_id,
        AVG(review_score) AS avg_review_score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
) r
    ON oi.order_id = r.order_id
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT oi.order_id) >= 50
ORDER BY average_review_score ASC
LIMIT 10;

-- QUERY 88 – Overall Review Score by Order Status
SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(r.order_id) AS reviewed_orders,
    ROUND(AVG(r.avg_review_score), 2) AS average_review_score
FROM olist_orders_clean o
JOIN (
    SELECT
        order_id,
        AVG(review_score) AS avg_review_score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
) r
    ON o.order_id = r.order_id
GROUP BY o.order_status
ORDER BY average_review_score ASC;

-- QUERY 89 – Monthly Customer Review Trend
SELECT
    DATE_FORMAT(
        STR_TO_DATE(r.review_creation_date, '%Y-%m-%d %H:%i:%s'),
        '%Y-%m'
    ) AS review_month,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM olist_order_reviews_dataset r
WHERE STR_TO_DATE(
    r.review_creation_date,
    '%Y-%m-%d %H:%i:%s'
) IS NOT NULL
GROUP BY review_month
ORDER BY review_month;

-- QUERY 90 – Review Response Time Analysis
SELECT
    COUNT(*) AS total_reviews,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                HOUR,
                STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
                STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
            )
        ), 2
    ) AS avg_response_hours,
    ROUND(
        MIN(
            TIMESTAMPDIFF(
                HOUR,
                STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
                STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
            )
        ), 2
    ) AS min_response_hours,
    ROUND(
        MAX(
            TIMESTAMPDIFF(
                HOUR,
                STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
                STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
            )
        ), 2
    ) AS max_response_hours
FROM olist_order_reviews_dataset
WHERE review_creation_date IS NOT NULL
  AND review_answer_timestamp IS NOT NULL
  AND STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s') IS NOT NULL
  AND STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s') IS NOT NULL;


-- QUERY 91 – Review Response Time Categories
SELECT
    CASE
        WHEN response_hours <= 24 THEN 'Within 24 Hours'
        WHEN response_hours <= 72 THEN '1-3 Days'
        WHEN response_hours <= 168 THEN '3-7 Days'
        ELSE 'Above 7 Days'
    END AS response_category,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM olist_order_reviews_dataset
         WHERE STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s') IS NOT NULL
           AND STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s') IS NOT NULL),
        2
    ) AS percentage
FROM (
    SELECT
        TIMESTAMPDIFF(
            HOUR,
            STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
        ) AS response_hours
    FROM olist_order_reviews_dataset
    WHERE STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s') IS NOT NULL
      AND STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s') IS NOT NULL
) AS response_data
GROUP BY response_category
ORDER BY total_reviews DESC;

-- QUERY 92 – Customer Review Score vs Response Time
SELECT
    CASE
        WHEN response_hours <= 24 THEN 'Within 24 Hours'
        WHEN response_hours <= 72 THEN '1-3 Days'
        WHEN response_hours <= 168 THEN '3-7 Days'
        ELSE 'Above 7 Days'
    END AS response_category,
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM (
    SELECT
        review_score,
        TIMESTAMPDIFF(
            HOUR,
            STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
        ) AS response_hours
    FROM olist_order_reviews_dataset
    WHERE STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s') IS NOT NULL
      AND STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s') IS NOT NULL
) AS review_response
GROUP BY response_category
ORDER BY average_review_score DESC;

-- QUERY 93 – Review Score Data Quality Check
SELECT
    COUNT(*) AS total_records,
    SUM(review_id IS NULL OR review_id = '') AS missing_review_ids,
    SUM(order_id IS NULL OR order_id = '') AS missing_order_ids,
    SUM(review_score IS NULL) AS missing_scores,
    SUM(review_score NOT BETWEEN 1 AND 5) AS invalid_scores,
    SUM(review_creation_date IS NULL OR review_creation_date = '') AS missing_creation_dates,
    SUM(review_answer_timestamp IS NULL OR review_answer_timestamp = '') AS missing_answer_dates
FROM olist_order_reviews_dataset;

-- QUERY 94 – Duplicate Review ID Analysis
SELECT
    COUNT(*) AS duplicate_review_id_groups,
    SUM(review_count - 1) AS extra_duplicate_records
FROM (
    SELECT
        review_id,
        COUNT(*) AS review_count
    FROM olist_order_reviews_dataset
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- QUERY 95 – Inspect Duplicate Review Records
SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT order_id) AS different_orders,
    COUNT(DISTINCT review_score) AS different_scores
FROM olist_order_reviews_dataset
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- QUERY 96 – Review Score Distribution by Order
SELECT
    review_score,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(DISTINCT order_id)
         FROM olist_order_reviews_dataset),
        2
    ) AS percentage
FROM (
    SELECT
        order_id,
        ROUND(AVG(review_score)) AS review_score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
) AS order_reviews
GROUP BY review_score
ORDER BY review_score DESC;

-- QUERY 97 – Customer Review Sentiment Classification
SELECT
    CASE
        WHEN avg_score >= 4 THEN 'Positive'
        WHEN avg_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS customer_sentiment,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(DISTINCT order_id)
         FROM olist_order_reviews_dataset),
        2
    ) AS percentage
FROM (
    SELECT
        order_id,
        AVG(review_score) AS avg_score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
) AS order_sentiment
GROUP BY customer_sentiment
ORDER BY total_orders DESC;

-- QUERY 98 – Review Score by Month and Sentiment
SELECT
    DATE_FORMAT(
        STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s'),
        '%Y-%m'
    ) AS review_month,
    CASE
        WHEN review_score >= 4 THEN 'Positive'
        WHEN review_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS customer_sentiment,
    COUNT(*) AS total_reviews
FROM olist_order_reviews_dataset
WHERE STR_TO_DATE(
    review_creation_date, '%Y-%m-%d %H:%i:%s'
) IS NOT NULL
GROUP BY review_month, customer_sentiment
ORDER BY review_month, customer_sentiment;

-- QUERY 99 – Overall Reviews Business KPI Summary
SELECT
    COUNT(*) AS total_review_records,
    COUNT(DISTINCT order_id) AS reviewed_orders,
    ROUND(AVG(review_score), 2) AS average_review_score,
    SUM(review_score = 5) AS five_star_reviews,
    SUM(review_score = 1) AS one_star_reviews,
    ROUND(
        SUM(review_score >= 4) * 100.0 / COUNT(*), 2
    ) AS positive_review_percentage,
    ROUND(
        SUM(review_score <= 2) * 100.0 / COUNT(*), 2
    ) AS negative_review_percentage
FROM olist_order_reviews_dataset;

-- QUERY 100 – Verify Products Dataset Import
SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_products
FROM olist_products_dataset;

-- QUERY 101 – Top 15 Product Categories
SELECT
    COALESCE(
        NULLIF(TRIM(product_category_name), ''),
        'Uncategorized'
    ) AS product_category,
    COUNT(*) AS total_products,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM olist_products_dataset),
        2
    ) AS percentage
FROM olist_products_dataset
GROUP BY product_category
ORDER BY total_products DESC
LIMIT 15;

-- QUERY 102 – Product Category Revenue Analysis
SELECT
    COALESCE(
        NULLIF(TRIM(p.product_category_name), ''),
        'Uncategorized'
    ) AS product_category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM olist_products_dataset p
JOIN olist_order_items_dataset oi
    ON p.product_id = oi.product_id
GROUP BY product_category
ORDER BY total_revenue DESC
LIMIT 15;

-- QUERY 103 – Product Price Analysis by Category
SELECT
    COALESCE(
        NULLIF(TRIM(p.product_category_name), ''),
        'Uncategorized'
    ) AS product_category,
    COUNT(DISTINCT p.product_id) AS total_products,
    ROUND(AVG(oi.price), 2) AS average_price,
    ROUND(MIN(oi.price), 2) AS minimum_price,
    ROUND(MAX(oi.price), 2) AS maximum_price
FROM olist_products_dataset p
JOIN olist_order_items_dataset oi
    ON p.product_id = oi.product_id
GROUP BY product_category
HAVING COUNT(*) >= 100
ORDER BY average_price DESC
LIMIT 15;

-- QUERY 104 – Product Weight and Dimensions Analysis
SELECT
    COUNT(*) AS total_products,
    ROUND(AVG(product_weight_g), 2) AS avg_weight_g,
    ROUND(AVG(product_length_cm), 2) AS avg_length_cm,
    ROUND(AVG(product_height_cm), 2) AS avg_height_cm,
    ROUND(AVG(product_width_cm), 2) AS avg_width_cm,
    MAX(product_weight_g) AS maximum_weight_g,
    MAX(product_length_cm) AS maximum_length_cm
FROM olist_products_dataset;


-- QUERY 105 – Product Dataset Missing Values
SELECT
    COUNT(*) AS total_products,
    SUM(product_category_name IS NULL OR TRIM(product_category_name) = '') AS missing_categories,
    SUM(product_name_length IS NULL) AS missing_name_lengths,
    SUM(product_description_length IS NULL) AS missing_description_lengths,
    SUM(product_photos_qty IS NULL) AS missing_photo_counts,
    SUM(product_weight_g IS NULL) AS missing_weights,
    SUM(product_length_cm IS NULL) AS missing_lengths,
    SUM(product_height_cm IS NULL) AS missing_heights,
    SUM(product_width_cm IS NULL) AS missing_widths
FROM olist_products_dataset;

-- QUERY 106 – Product Weight Category Analysis
SELECT
    CASE
        WHEN product_weight_g < 1000 THEN 'Lightweight (<1 kg)'
        WHEN product_weight_g < 5000 THEN 'Medium (1-5 kg)'
        WHEN product_weight_g < 10000 THEN 'Heavy (5-10 kg)'
        ELSE 'Very Heavy (10+ kg)'
    END AS weight_category,
    COUNT(*) AS total_products,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM olist_products_dataset
         WHERE product_weight_g IS NOT NULL),
        2
    ) AS percentage
FROM olist_products_dataset
WHERE product_weight_g IS NOT NULL
GROUP BY weight_category
ORDER BY total_products DESC;

-- QUERY 107 – Product Photo Quantity Analysis
SELECT
    product_photos_qty,
    COUNT(*) AS total_products,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM olist_products_dataset
         WHERE product_photos_qty IS NOT NULL),
        2
    ) AS percentage
FROM olist_products_dataset
WHERE product_photos_qty IS NOT NULL
GROUP BY product_photos_qty
ORDER BY product_photos_qty;

-- QUERY 108 – Product Description Length Analysis
SELECT
    CASE
        WHEN product_description_length < 100 THEN 'Short (<100 characters)'
        WHEN product_description_length < 500 THEN 'Medium (100-499 characters)'
        WHEN product_description_length < 1000 THEN 'Long (500-999 characters)'
        ELSE 'Very Long (1000+ characters)'
    END AS description_category,
    COUNT(*) AS total_products,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM olist_products_dataset
         WHERE product_description_length IS NOT NULL),
        2
    ) AS percentage
FROM olist_products_dataset
WHERE product_description_length IS NOT NULL
GROUP BY description_category
ORDER BY total_products DESC;

-- QUERY 109 – Product Volume Analysis
SELECT
    CASE
        WHEN product_length_cm * product_height_cm * product_width_cm < 1000
            THEN 'Small (<1000 cm3)'
        WHEN product_length_cm * product_height_cm * product_width_cm < 10000
            THEN 'Medium (1000-9999 cm3)'
        WHEN product_length_cm * product_height_cm * product_width_cm < 50000
            THEN 'Large (10000-49999 cm3)'
        ELSE 'Very Large (50000+ cm3)'
    END AS product_size,
    COUNT(*) AS total_products,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM olist_products_dataset
         WHERE product_length_cm IS NOT NULL
           AND product_height_cm IS NOT NULL
           AND product_width_cm IS NOT NULL),
        2
    ) AS percentage
FROM olist_products_dataset
WHERE product_length_cm IS NOT NULL
  AND product_height_cm IS NOT NULL
  AND product_width_cm IS NOT NULL
GROUP BY product_size
ORDER BY total_products DESC;


-- QUERY 110 – Verify Sellers Table
SHOW TABLES LIKE 'olist_sellers_dataset';


-- QUERY 111 – Check Seller Dataset Records
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    COUNT(*) - COUNT(DISTINCT seller_id) AS duplicate_records
FROM olist_sellers_dataset;

-- QUERY 112 – Create Clean Sellers Table
CREATE TABLE olist_sellers_clean AS
SELECT DISTINCT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM olist_sellers_dataset;

-- QUERY 112 – Verify Clean Sellers Table
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT seller_id) AS unique_sellers
FROM olist_sellers_clean;

-- QUERY 113 – Seller Distribution by State
SELECT
    seller_state,
    COUNT(*) AS total_sellers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM olist_sellers_clean),
        2
    ) AS seller_percentage
FROM olist_sellers_clean
GROUP BY seller_state
ORDER BY total_sellers DESC;

-- QUERY 114 – Seller Distribution by City
SELECT
    seller_city,
    seller_state,
    COUNT(*) AS total_sellers
FROM olist_sellers_clean
GROUP BY seller_city, seller_state
ORDER BY total_sellers DESC
LIMIT 15;


-- QUERY 115 – Seller City and State Data Quality
SELECT
    COUNT(*) AS total_sellers,
    SUM(CASE WHEN seller_city IS NULL OR TRIM(seller_city) = '' THEN 1 ELSE 0 END) AS missing_city,
    SUM(CASE WHEN seller_state IS NULL OR TRIM(seller_state) = '' THEN 1 ELSE 0 END) AS missing_state,
    COUNT(DISTINCT seller_city) AS unique_cities,
    COUNT(DISTINCT seller_state) AS unique_states
FROM olist_sellers_clean;


-- QUERY 116 – Seller Revenue by State
SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM olist_sellers_clean s
JOIN olist_order_items_dataset oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY total_revenue DESC;


-- QUERY 117 – Customer State vs Seller State
SELECT
    CASE
        WHEN s.seller_state = c.customer_state
            THEN 'Same State'
        ELSE 'Different State'
    END AS delivery_type,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
GROUP BY delivery_type
ORDER BY total_orders DESC;

-- QUERY 117A – Diagnose Table Joins
SELECT
    COUNT(*) AS total_order_items,

    COUNT(o.order_id) AS matched_orders,

    COUNT(c.customer_id) AS matched_customers,

    COUNT(s.seller_id) AS matched_sellers

FROM olist_order_items_dataset oi

LEFT JOIN olist_orders_clean o
    ON oi.order_id = o.order_id

LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id

LEFT JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id;
    
    
    -- QUERY 117B – Corrected Join Verification
    SELECT
    COUNT(*) AS total_order_items,
    COUNT(o.order_id) AS matched_orders,
    COUNT(c.customer_id) AS matched_customers,
    COUNT(s.seller_id) AS matched_sellers
FROM olist_order_items_dataset oi
LEFT JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
LEFT JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id;
    
    -- QUERY 117C – Verify Customer Records
    SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    SUM(
        CASE
            WHEN customer_id IS NULL OR TRIM(customer_id) = ''
            THEN 1 ELSE 0
        END
    ) AS missing_customer_ids
FROM olist_customers_dataset;

-- QUERY 117D – Check Customer Tables
SHOW TABLES LIKE '%customer%';

-- QUERY 117E – Reimport Customer Dataset
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_customers_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);


-- QUERY 117E – Import Customer Dataset
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_customers_dataset
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);


-- QUERY 117F – Verify Customer Data
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM olist_customers_dataset;

-- QUERY 117G – Create Clean Customer Table
CREATE TABLE olist_customers_clean AS
SELECT DISTINCT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM olist_customers_dataset;

-- QUERY 117G – Verify Clean Customer Table
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM olist_customers_clean;

-- QUERY 117H – Same-State vs Different-State Orders
SELECT
    CASE
        WHEN s.seller_state = c.customer_state
            THEN 'Same State'
        ELSE 'Different State'
    END AS delivery_type,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
GROUP BY delivery_type
ORDER BY total_orders DESC;


-- QUERY 117I – Verify Seller and Customer State Matching
SELECT
    COUNT(*) AS total_item_records,
    SUM(CASE
        WHEN s.seller_state = c.customer_state THEN 1
        ELSE 0
    END) AS same_state_items,
    SUM(CASE
        WHEN s.seller_state <> c.customer_state THEN 1
        ELSE 0
    END) AS different_state_items,
    SUM(CASE
        WHEN s.seller_state IS NULL OR c.customer_state IS NULL THEN 1
        ELSE 0
    END) AS missing_state_items
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id;
    
    
    -- QUERY 118 – Inspect Seller and Customer State Pairs
    SELECT
    s.seller_state,
    c.customer_state,
    COUNT(*) AS total_items
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
GROUP BY
    s.seller_state,
    c.customer_state
ORDER BY total_items DESC
LIMIT 20;


-- QUERY 119 – Corrected Same-State vs Different-State Analysis
SELECT
    CASE
        WHEN TRIM(s.seller_state) = TRIM(c.customer_state)
            THEN 'Same State'
        ELSE 'Different State'
    END AS delivery_type,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
GROUP BY delivery_type
ORDER BY total_orders DESC;


-- QUERY 120 – Direct State Matching Check
SELECT
    COUNT(*) AS total_items,
    SUM(s.seller_state = c.customer_state) AS exact_matches,
    SUM(TRIM(s.seller_state) = TRIM(c.customer_state)) AS trimmed_matches,
    SUM(BINARY s.seller_state = BINARY c.customer_state) AS binary_matches
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id;
    
    
    
    -- QUERY 121 – Inspect State Values and Hidden Characters
    SELECT
    s.seller_state,
    c.customer_state,
    HEX(s.seller_state) AS seller_state_hex,
    HEX(c.customer_state) AS customer_state_hex,
    LENGTH(s.seller_state) AS seller_length,
    LENGTH(c.customer_state) AS customer_length,
    COUNT(*) AS total_items
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
WHERE s.seller_state LIKE '%SP%'
  AND c.customer_state LIKE '%SP%'
GROUP BY
    s.seller_state,
    c.customer_state,
    HEX(s.seller_state),
    HEX(c.customer_state),
    LENGTH(s.seller_state),
    LENGTH(c.customer_state);
    
    
    -- QUERY 121A – Lightweight State Check
    SELECT
    seller_state,
    HEX(seller_state) AS state_hex,
    LENGTH(seller_state) AS state_length
FROM olist_sellers_clean
WHERE seller_state = 'SP'
LIMIT 5;

-- QUERY 121B – Check Customer State Values
SELECT
    customer_state,
    HEX(customer_state) AS state_hex,
    LENGTH(customer_state) AS state_length
FROM olist_customers_clean
WHERE customer_state = 'SP'
LIMIT 5;

-- QUERY 121C – Check Customer State Distribution
SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM olist_customers_clean
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 10;

-- QUERY 121D – Test SP-to-SP Matching
SELECT
    COUNT(*) AS same_state_items
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
WHERE s.seller_state = 'SP'
  AND c.customer_state = 'SP';
  
  
 -- QUERY 121E – Verify Order-to-Customer Matching
  SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN c.customer_state = 'SP' THEN 1 ELSE 0 END) AS sp_customer_orders,
    SUM(CASE WHEN c.customer_state = 'RJ' THEN 1 ELSE 0 END) AS rj_customer_orders
FROM olist_orders_clean o
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id;
    
   -- QUERY 121F – Inspect Actual Customer State Values
    SELECT
    CONCAT('[', customer_state, ']') AS state_value,
    HEX(customer_state) AS state_hex,
    LENGTH(customer_state) AS state_length,
    COUNT(*) AS total_customers
FROM olist_customers_clean
GROUP BY
    customer_state,
    HEX(customer_state),
    LENGTH(customer_state)
ORDER BY total_customers DESC
LIMIT 10;

-- QUERY 121G – Clean Customer State Values
UPDATE olist_customers_clean
SET customer_state = TRIM(TRAILING '\r' FROM customer_state);

-- QUERY 121G – Remove Hidden Characters
UPDATE olist_customers_clean
SET customer_state = TRIM(TRAILING '\r' FROM customer_state)
WHERE customer_id IS NOT NULL;


-- QUERY 121G – Temporarily Disable Safe Updates
SET SQL_SAFE_UPDATES = 0;

-- QUERY 121H – Clean Customer State Values
UPDATE olist_customers_clean
SET customer_state = TRIM(TRAILING '\r' FROM customer_state);

-- QUERY 121I – Verify Customer State Cleaning
SELECT
    customer_state,
    HEX(customer_state) AS state_hex,
    LENGTH(customer_state) AS state_length,
    COUNT(*) AS total_customers
FROM olist_customers_clean
GROUP BY customer_state, HEX(customer_state), LENGTH(customer_state)
ORDER BY total_customers DESC
LIMIT 10;


-- QUERY 121J – Same-State vs Different-State Orders
SELECT
    CASE
        WHEN s.seller_state = c.customer_state
        THEN 'Same State'
        ELSE 'Different State'
    END AS delivery_type,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
GROUP BY delivery_type
ORDER BY total_orders DESC;


-- QUERY 121K – Verify Total Order Coverage
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE
        WHEN seller_state = customer_state
        THEN order_id
    END) AS same_state_orders,
    COUNT(DISTINCT CASE
        WHEN seller_state <> customer_state
        THEN order_id
    END) AS different_state_orders
FROM (
    SELECT
        oi.order_id,
        s.seller_state,
        c.customer_state
    FROM olist_order_items_dataset oi
    JOIN olist_sellers_clean s
        ON oi.seller_id = s.seller_id
    JOIN olist_orders_clean o
        ON oi.order_id = o.order_id
    JOIN olist_customers_clean c
        ON o.customer_id = c.customer_id
) AS state_analysis;


-- QUERY 121L – Order-level geographical classification
SELECT
    CASE
        WHEN SUM(s.seller_state = c.customer_state) > 0
         AND SUM(s.seller_state <> c.customer_state) > 0
            THEN 'Both'
        WHEN SUM(s.seller_state = c.customer_state) > 0
            THEN 'Same State Only'
        ELSE 'Different State Only'
    END AS order_type,
    COUNT(*) AS total_orders
FROM olist_order_items_dataset oi
JOIN olist_sellers_clean s
    ON oi.seller_id = s.seller_id
JOIN olist_orders_clean o
    ON oi.order_id = o.order_id
JOIN olist_customers_clean c
    ON o.customer_id = c.customer_id
GROUP BY oi.order_id;

-- QUERY 121M – Final Geographical Order Summary
SELECT
    order_type,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS order_percentage
FROM (
    SELECT
        oi.order_id,
        CASE
            WHEN SUM(s.seller_state = c.customer_state) > 0
             AND SUM(s.seller_state <> c.customer_state) > 0
                THEN 'Both'
            WHEN SUM(s.seller_state = c.customer_state) > 0
                THEN 'Same State Only'
            ELSE 'Different State Only'
        END AS order_type
    FROM olist_order_items_dataset oi
    JOIN olist_sellers_clean s
        ON oi.seller_id = s.seller_id
    JOIN olist_orders_clean o
        ON oi.order_id = o.order_id
    JOIN olist_customers_clean c
        ON o.customer_id = c.customer_id
    GROUP BY oi.order_id
) AS classified_orders
GROUP BY order_type
ORDER BY total_orders DESC;


-- QUERY 122 – Final Business KPI Dashboard
SELECT
    (SELECT COUNT(DISTINCT order_id)
     FROM olist_orders_clean) AS total_orders,

    (SELECT COUNT(DISTINCT customer_id)
     FROM olist_customers_clean) AS total_customers,

    (SELECT COUNT(DISTINCT product_id)
     FROM olist_products_dataset) AS total_products,

    (SELECT COUNT(DISTINCT seller_id)
     FROM olist_sellers_clean) AS total_sellers,

    (SELECT ROUND(SUM(price), 2)
     FROM olist_order_items_dataset) AS total_item_revenue,

    (SELECT ROUND(AVG(price), 2)
     FROM olist_order_items_dataset) AS avg_item_price,

    (SELECT ROUND(SUM(payment_value), 2)
     FROM olist_order_payments_dataset) AS total_payment_value,

    (SELECT ROUND(AVG(review_score), 2)
     FROM olist_order_reviews_dataset) AS avg_review_score;




-- QUERY 123 – Final Data Validation
SELECT
    'Orders' AS table_name,
    COUNT(*) AS total_records,
    SUM(order_id IS NULL) AS missing_ids
FROM olist_orders_clean

UNION ALL

SELECT
    'Customers',
    COUNT(*),
    SUM(customer_id IS NULL)
FROM olist_customers_clean

UNION ALL

SELECT
    'Sellers',
    COUNT(*),
    SUM(seller_id IS NULL)
FROM olist_sellers_clean

UNION ALL

SELECT
    'Products',
    COUNT(*),
    SUM(product_id IS NULL)
FROM olist_products_dataset

UNION ALL

SELECT
    'Order Items',
    COUNT(*),
    SUM(order_id IS NULL)
FROM olist_order_items_dataset

UNION ALL

SELECT
    'Payments',
    COUNT(*),
    SUM(order_id IS NULL)
FROM olist_order_payments_dataset

UNION ALL

SELECT
    'Reviews',
    COUNT(*),
    SUM(order_id IS NULL)
FROM olist_order_reviews_dataset;

