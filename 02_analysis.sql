-- Product / Business Analytics using the Olist Brazilian E-Commerce dataset
-- SQLite-compatible SQL
-- Dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

-- Q1. Monthly revenue (excluding canceled/unavailable orders)
SELECT
    SUBSTR(orders.order_purchase_timestamp, 1, 7) AS month,
    ROUND(SUM(order_items.price + order_items.freight_value), 2) AS revenue
FROM orders
INNER JOIN order_items
    ON orders.order_id = order_items.order_id
WHERE orders.order_status NOT IN ('canceled', 'unavailable')
GROUP BY month
ORDER BY month;

-- Q2. Top product categories by revenue
SELECT
    COALESCE(
        category_translation.product_category_name_english,
        products.product_category_name
    ) AS category,

    ROUND(SUM(order_items.price + order_items.freight_value), 2) AS revenue,

    COUNT(DISTINCT order_items.order_id) AS orders

FROM orders

INNER JOIN order_items
    ON orders.order_id = order_items.order_id

INNER JOIN products
    ON order_items.product_id = products.product_id

LEFT JOIN category_translation
    ON products.product_category_name =
       category_translation.product_category_name

WHERE orders.order_status NOT IN ('canceled', 'unavailable')

GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


-- Q3. Average order value
WITH order_value AS (
    SELECT
        orders.order_id,
        SUM(order_items.price + order_items.freight_value) AS order_value
    FROM orders
    INNER JOIN order_items
        ON orders.order_id = order_items.order_id
    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY orders.order_id
)
SELECT
    ROUND(AVG(order_value), 2) AS average_order_value,
    COUNT(*) AS qualifying_orders
FROM order_value;


-- Q4. Repeat-customer rate
WITH customer_orders AS (
    SELECT
        customers.customer_unique_id,
        COUNT(DISTINCT orders.order_id) AS order_count
    FROM customers 
    INNER JOIN orders 
        ON customers.customer_id = orders.customer_id
    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY customers.customer_unique_id
)
SELECT
    ROUND(
        100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS repeat_customer_rate_pct,
    COUNT(*) AS customers
FROM customer_orders;


-- Q5. Revenue by customer state
SELECT
    customers.customer_state,
    ROUND(SUM(order_items.price + order_items.freight_value), 2) AS revenue,
    COUNT(DISTINCT orders.order_id) AS orders
FROM customers 
INNER JOIN orders 
    ON customers.customer_id = orders.customer_id
INNER JOIN order_items 
    ON orders.order_id = order_items.order_id
WHERE orders.order_status NOT IN ('canceled', 'unavailable')
GROUP BY customers.customer_state
ORDER BY revenue DESC;


-- Q6. Payment method usage and average payment value
SELECT
    payments.payment_type,
    COUNT(DISTINCT payments.order_id) AS orders,
    ROUND(AVG(payments.payment_value), 2) AS avg_payment_value,
    ROUND(SUM(payments.payment_value), 2) AS total_payment_value
FROM payments
WHERE payment_type <> 'not_defined'
GROUP BY payments.payment_type
ORDER BY total_payment_value DESC;


-- Q7. Average review score by category
SELECT
    COALESCE(category_translation.product_category_name_english,
    products.product_category_name
    ) AS category,
    ROUND(AVG(reviews.review_score), 2) AS avg_review_score,
    COUNT(DISTINCT reviews.review_id) AS reviews    
    --counts number of unique reviews associated with each category    
FROM reviews
INNER JOIN order_items
    ON reviews.order_id = order_items.order_id
INNER JOIN products
    ON order_items.product_id = products.product_id
LEFT JOIN category_translation
    ON products.product_category_name =
       category_translation.product_category_name
GROUP BY category
HAVING COUNT(DISTINCT reviews.review_id) >= 100
ORDER BY avg_review_score DESC;



-- Q8. High-revenue categories with strong customer ratings.
-- Revenue and rating are calculated separately before joining to avoid
-- multiplying item revenue when an order has multiple items.
WITH category_revenue AS (
    SELECT
        COALESCE(
            category_translation.product_category_name_english,
            products.product_category_name
        ) AS category,

        SUM(order_items.price + order_items.freight_value) AS revenue,

        COUNT(DISTINCT order_items.order_id) AS orders

    FROM orders

    INNER JOIN order_items
        ON orders.order_id = order_items.order_id

    INNER JOIN products
        ON order_items.product_id = products.product_id

    LEFT JOIN category_translation
        ON products.product_category_name =
           category_translation.product_category_name

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')

    GROUP BY category
),

category_rating AS (
    SELECT
        COALESCE(
            category_translation.product_category_name_english,
            products.product_category_name
        ) AS category,

        AVG(reviews.review_score) AS avg_rating,

        COUNT(DISTINCT reviews.review_id) AS reviews

    FROM reviews

    INNER JOIN order_items
        ON reviews.order_id = order_items.order_id

    INNER JOIN products
        ON order_items.product_id = products.product_id

    LEFT JOIN category_translation
        ON products.product_category_name =
           category_translation.product_category_name

    GROUP BY category

    HAVING COUNT(DISTINCT reviews.review_id) >= 100
)

SELECT
    category_revenue.category,
    ROUND(category_revenue.revenue, 2) AS revenue,
    category_revenue.orders,
    ROUND(category_rating.avg_rating, 2) AS avg_rating,
    category_rating.reviews

FROM category_revenue

INNER JOIN category_rating
    ON category_revenue.category = category_rating.category

WHERE category_rating.avg_rating >= 4.0

ORDER BY category_revenue.revenue DESC;

-- Q9. Monthly revenue growth using a window function.
-- Partial first/last months should be interpreted cautiously. Can give misleading growth rates if
-- partial months are compared with full months.
WITH monthly_revenue AS (
    SELECT
        SUBSTR(orders.order_purchase_timestamp, 1, 7) AS month,
        SUM(order_items.price + order_items.freight_value) AS revenue
    FROM orders
    INNER JOIN order_items
        ON orders.order_id = order_items.order_id
    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY month
),
previous_month AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_revenue
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        100.0 * (revenue - previous_revenue)
        / NULLIF(previous_revenue, 0),
        2
    ) AS mom_growth_pct
--month on month growth
FROM previous_month
ORDER BY month;
