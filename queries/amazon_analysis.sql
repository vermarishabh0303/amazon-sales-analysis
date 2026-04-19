-- ============================================================
--  AMAZON SALES ANALYSIS — 22 BUSINESS PROBLEMS
--  Author: Rishabh Verma | Tool: PostgreSQL
-- ============================================================

-- Q1: Top 5 Products by Revenue
SELECT p.product_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Q2: Top 5 Customers by Orders
SELECT c.customer_name, c.city,
    COUNT(o.order_id) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_orders DESC
LIMIT 5;

-- Q3: Revenue by Category
SELECT cat.category_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN category cat ON p.category_id = cat.category_id
GROUP BY cat.category_name
ORDER BY total_revenue DESC;

-- Q4: Average Order Value (AOV)
WITH order_revenue AS (
    SELECT order_id,
        SUM(quantity * price_per_unit) AS order_total
    FROM order_items
    GROUP BY order_id
)
SELECT ROUND(AVG(order_total), 2) AS avg_order_value
FROM order_revenue;

-- Q5: Monthly Revenue Trend
SELECT DATE_TRUNC('month', o.order_date) AS month,
    SUM(oi.quantity * oi.price_per_unit) AS monthly_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY month;

-- Q6: Orders Not Delivered
SELECT o.order_id, c.customer_name, o.order_date,
    s.delivery_status, s.shipping_providers
FROM orders o
JOIN shippings s ON o.order_id = s.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE s.delivery_status != 'Delivered'
ORDER BY o.order_date DESC;

-- Q7: Top Sellers by Revenue
SELECT sl.seller_name, sl.origin_state,
    SUM(oi.quantity * oi.price_per_unit) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers sl ON o.seller_id = sl.seller_id
GROUP BY sl.seller_id, sl.seller_name, sl.origin_state
ORDER BY total_revenue DESC;

-- Q8: Low Inventory Products (stock < 20)
SELECT p.product_name, cat.category_name,
    inv.warehouse_id, inv.stock, inv.last_stock_date
FROM inventory inv
JOIN products p ON inv.product_id = p.product_id
JOIN category cat ON p.category_id = cat.category_id
WHERE inv.stock < 20
ORDER BY inv.stock ASC;

-- Q9: Payment Success Rate
SELECT
    COUNT(*) AS total_payments,
    SUM(CASE WHEN payment_status = 'Payment Successed' THEN 1 ELSE 0 END) AS successful,
    SUM(CASE WHEN payment_status = 'Payment Failed'    THEN 1 ELSE 0 END) AS failed,
    SUM(CASE WHEN payment_status = 'Refunded'          THEN 1 ELSE 0 END) AS refunded,
    ROUND(100.0 * SUM(CASE WHEN payment_status = 'Payment Successed' THEN 1 ELSE 0 END)
        / COUNT(*), 2) AS success_rate_pct
FROM payments;

-- Q10: High-Value Customers (Top 10%)
WITH customer_revenue AS (
    SELECT c.customer_id, c.customer_name, c.city, c.state,
        SUM(oi.quantity * oi.price_per_unit) AS lifetime_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name, c.city, c.state
),
ranked AS (
    SELECT *, NTILE(10) OVER (ORDER BY lifetime_value DESC) AS decile
    FROM customer_revenue
)
SELECT customer_name, city, state,
    ROUND(lifetime_value, 2) AS lifetime_value
FROM ranked
WHERE decile = 1
ORDER BY lifetime_value DESC;

-- Q11: Return Rate by Product
SELECT p.product_name,
    COUNT(oi.order_item_id) AS total_orders,
    SUM(CASE WHEN s.return_date IS NOT NULL
             THEN 1 ELSE 0 END) AS total_returns,
    ROUND(100.0 * SUM(CASE WHEN s.return_date IS NOT NULL
             THEN 1 ELSE 0 END) / COUNT(oi.order_item_id), 2) AS return_rate_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN shippings s ON oi.order_id = s.order_id
GROUP BY p.product_id, p.product_name
ORDER BY return_rate_pct DESC;

-- Q12: Revenue by State and City
SELECT c.state, c.city,
    SUM(oi.quantity * oi.price_per_unit) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.state, c.city
ORDER BY total_revenue DESC
LIMIT 15;

-- Q13: Inactive Customers (No Order in Last 6 Months)
SELECT c.customer_name, c.city, c.state,
    MAX(o.order_date) AS last_order_date,
    COUNT(o.order_id) AS total_orders_ever
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city, c.state
HAVING MAX(o.order_date) < NOW() - INTERVAL '6 months'
ORDER BY last_order_date ASC;

-- Q14: Popular Order Time Slots
SELECT
    CASE
        WHEN EXTRACT(HOUR FROM order_date) BETWEEN 6  AND 11 THEN 'Morning (6-11am)'
        WHEN EXTRACT(HOUR FROM order_date) BETWEEN 12 AND 16 THEN 'Afternoon (12-4pm)'
        WHEN EXTRACT(HOUR FROM order_date) BETWEEN 17 AND 20 THEN 'Evening (5-8pm)'
        ELSE 'Night (9pm-5am)'
    END AS time_slot,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY time_slot
ORDER BY total_orders DESC;

-- Q15: Profit Margin per Product
SELECT p.product_name, cat.category_name,
    p.price, p.cogs,
    ROUND(p.price - p.cogs, 2) AS profit_per_unit,
    ROUND(100.0 * (p.price - p.cogs) / p.price, 2) AS margin_pct
FROM products p
JOIN category cat ON p.category_id = cat.category_id
ORDER BY margin_pct DESC;

-- Q16: Most Returned Product Categories
SELECT cat.category_name,
    COUNT(*) AS total_returns
FROM shippings s
JOIN orders o ON s.order_id = o.order_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN category cat ON p.category_id = cat.category_id
WHERE s.delivery_status = 'Returned'
GROUP BY cat.category_name
ORDER BY total_returns DESC;

-- Q17: Shipping Provider Performance
SELECT shipping_providers,
    COUNT(*) AS total_shipments,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered,
    SUM(CASE WHEN delivery_status = 'Returned'  THEN 1 ELSE 0 END) AS returned,
    SUM(CASE WHEN delivery_status = 'Pending'   THEN 1 ELSE 0 END) AS pending,
    ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END)
        / COUNT(*), 2) AS delivery_rate_pct
FROM shippings
GROUP BY shipping_providers
ORDER BY delivery_rate_pct DESC;

-- Q18: Top Product per Seller (Window Function)
WITH seller_product_revenue AS (
    SELECT sl.seller_name, p.product_name,
        SUM(oi.quantity * oi.price_per_unit) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    JOIN sellers sl ON o.seller_id = sl.seller_id
    GROUP BY sl.seller_name, p.product_name
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY seller_name ORDER BY revenue DESC) AS rnk
    FROM seller_product_revenue
)
SELECT seller_name, product_name, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rnk = 1
ORDER BY revenue DESC;

-- Q19: Month-over-Month Revenue Growth
WITH monthly AS (
    SELECT DATE_TRUNC('month', o.order_date) AS month,
        SUM(oi.quantity * oi.price_per_unit) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT month,
    ROUND(revenue, 2) AS revenue,
    ROUND(LAG(revenue) OVER (ORDER BY month), 2) AS prev_month_revenue,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS revenue_change,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2) AS growth_pct
FROM monthly
ORDER BY month;

-- Q20: Customer Cohort Retention
WITH first_order AS (
    SELECT customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM orders
    GROUP BY customer_id
),
order_months AS (
    SELECT o.customer_id,
        DATE_TRUNC('month', o.order_date) AS order_month,
        f.cohort_month
    FROM orders o
    JOIN first_order f ON o.customer_id = f.customer_id
)
SELECT cohort_month,
    COUNT(DISTINCT customer_id) AS cohort_size,
    COUNT(DISTINCT CASE WHEN order_month = cohort_month + INTERVAL '1 month'
        THEN customer_id END) AS retained_m1,
    COUNT(DISTINCT CASE WHEN order_month = cohort_month + INTERVAL '2 months'
        THEN customer_id END) AS retained_m2,
    COUNT(DISTINCT CASE WHEN order_month = cohort_month + INTERVAL '3 months'
        THEN customer_id END) AS retained_m3
FROM order_months
GROUP BY cohort_month
ORDER BY cohort_month;

-- Q21: Revenue Contribution % by Category
WITH cat_revenue AS (
    SELECT cat.category_name,
        SUM(oi.quantity * oi.price_per_unit) AS revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    JOIN category cat ON p.category_id = cat.category_id
    GROUP BY cat.category_name
)
SELECT category_name,
    ROUND(revenue, 2) AS revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS contribution_pct,
    ROUND(SUM(revenue) OVER (ORDER BY revenue DESC), 2) AS running_total
FROM cat_revenue
ORDER BY revenue DESC;

-- Q22: Stored Procedure — Sales Report by Date Range
CREATE OR REPLACE PROCEDURE get_sales_report(
    p_start_date DATE,
    p_end_date   DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_orders     INT;
    v_customers  INT;
    v_revenue    NUMERIC;
    v_aov        NUMERIC;
BEGIN
    SELECT
        COUNT(DISTINCT o.order_id),
        COUNT(DISTINCT o.customer_id),
        ROUND(SUM(oi.quantity * oi.price_per_unit), 2),
        ROUND(AVG(oi.quantity * oi.price_per_unit), 2)
    INTO v_orders, v_customers, v_revenue, v_aov
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_date BETWEEN p_start_date AND p_end_date;

    RAISE NOTICE '===== SALES REPORT =====';
    RAISE NOTICE 'Period          : % to %', p_start_date, p_end_date;
    RAISE NOTICE 'Total Orders    : %', v_orders;
    RAISE NOTICE 'Unique Customers: %', v_customers;
    RAISE NOTICE 'Total Revenue   : Rs. %', v_revenue;
    RAISE NOTICE 'Avg Order Value : Rs. %', v_aov;
    RAISE NOTICE '========================';
END;
$$;

CALL get_sales_report('2023-01-01', '2023-12-31');
