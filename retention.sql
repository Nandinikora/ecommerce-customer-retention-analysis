USE ecommerce_analysis;

-- 1. How many shoppers placed more than one order?
WITH shopper_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist_orders_dataset AS o
    JOIN customers AS c ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_shoppers,
    SUM(order_count >= 2) AS repeat_shoppers,
    ROUND(100.0 * SUM(order_count >= 2) / COUNT(*), 2) AS repeat_purchase_pct
FROM shopper_orders;

-- 2. How many shoppers returned the month after their first order?
WITH shopper_months AS (
    SELECT DISTINCT
        c.customer_unique_id,
        CAST(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS DATE) AS order_month
    FROM olist_orders_dataset AS o
    JOIN customers AS c ON c.customer_id = o.customer_id
),
first_purchases AS (
    SELECT customer_unique_id, MIN(order_month) AS first_month
    FROM shopper_months
    GROUP BY customer_unique_id
)
SELECT
    f.first_month,
    COUNT(*) AS new_shoppers,
    COUNT(m.customer_unique_id) AS returned_next_month,
    ROUND(COUNT(m.customer_unique_id) / COUNT(*), 6) AS retention_rate
FROM first_purchases AS f
LEFT JOIN shopper_months AS m
    ON m.customer_unique_id = f.customer_unique_id
   AND m.order_month = DATE_ADD(f.first_month, INTERVAL 1 MONTH)
-- Include only groups with a full following month of observation.
WHERE DATE_ADD(f.first_month, INTERVAL 1 MONTH) <
      (SELECT MAX(order_month) FROM shopper_months)
GROUP BY f.first_month
ORDER BY f.first_month;
