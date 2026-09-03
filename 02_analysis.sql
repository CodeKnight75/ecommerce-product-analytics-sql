-- Product / Business Analytics using the Olist Brazilian E-Commerce dataset
-- SQLite-compatible SQL
-- Dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

-- Q1. Monthly revenue (excluding canceled/unavailable orders)
SELECT
    substr(o.order_purchase_timestamp, 1, 7) AS month,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY month
ORDER BY month;


-- Q2. Top product categories by revenue
SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue,
    COUNT(DISTINCT oi.order_id) AS orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


-- Q3. Average order value
WITH order_value AS (
    SELECT
        o.order_id,
        SUM(oi.price + oi.freight_value) AS order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY o.order_id
)
SELECT
    ROUND(AVG(order_value), 2) AS average_order_value,
    COUNT(*) AS qualifying_orders
FROM order_value;


-- Q4. Repeat-customer rate
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY c.customer_unique_id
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
    c.customer_state,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue,
    COUNT(DISTINCT o.order_id) AS orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_state
ORDER BY revenue DESC;


-- Q6. Payment method usage and average payment value
SELECT
    payment_type,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(AVG(payment_value), 2) AS avg_payment_value,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY total_payment_value DESC;


-- Q7. Average review score by category
SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    COUNT(DISTINCT r.review_id) AS reviews
FROM reviews r
JOIN order_items oi ON r.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
HAVING COUNT(DISTINCT r.review_id) >= 100
ORDER BY avg_review_score DESC;


-- Q8. High-revenue categories with strong customer ratings.
-- Revenue and rating are calculated separately before joining to avoid
-- multiplying item revenue when an order has multiple items.
WITH category_revenue AS (
    SELECT
        COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
        SUM(oi.price + oi.freight_value) AS revenue,
        COUNT(DISTINCT oi.order_id) AS orders
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY category
),
category_rating AS (
    SELECT
        COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
        AVG(r.review_score) AS avg_rating,
        COUNT(DISTINCT r.review_id) AS reviews
    FROM reviews r
    JOIN order_items oi ON r.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY category
    HAVING COUNT(DISTINCT r.review_id) >= 100
)
SELECT
    cr.category,
    ROUND(cr.revenue, 2) AS revenue,
    cr.orders,
    ROUND(rt.avg_rating, 2) AS avg_rating,
    rt.reviews
FROM category_revenue cr
JOIN category_rating rt ON cr.category = rt.category
WHERE rt.avg_rating >= 4.0
ORDER BY cr.revenue DESC;


-- Q9. Monthly revenue growth using a window function.
-- Partial first/last months should be interpreted cautiously.
WITH monthly_revenue AS (
    SELECT
        substr(o.order_purchase_timestamp, 1, 7) AS month,
        SUM(oi.price + oi.freight_value) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY month
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY month;
