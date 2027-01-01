SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

SELECT order_estimated_delivery_date AS promised,
       order_delivered_customer_date AS actual
FROM orders
WHERE order_status = 'delivered'
LIMIT 10;

SELECT COUNT(*) AS late_orders
FROM orders
WHERE order_status = 'delivered'
  AND date(order_delivered_customer_date) > date(order_estimated_delivery_date);
  
SELECT strftime('%Y-%m', order_purchase_timestamp) AS month,
       COUNT(*) AS late_orders
FROM orders
WHERE order_status = 'delivered'
  AND date(order_delivered_customer_date) > date(order_estimated_delivery_date)
GROUP BY month
ORDER BY month;

SELECT strftime('%Y-%m', order_purchase_timestamp) AS month,
       COUNT(*) AS delivered_orders,
       SUM(date(order_delivered_customer_date) > date(order_estimated_delivery_date)) AS late_orders,
       ROUND(100.0 * SUM(date(order_delivered_customer_date) > date(order_estimated_delivery_date))
             / COUNT(*), 1) AS late_percent
FROM orders
WHERE order_status = 'delivered'
GROUP BY month
ORDER BY late_percent DESC;

SELECT CASE
         WHEN date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date)
         THEN 'Late' ELSE 'On time'
       END AS delivery,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY delivery;

SELECT c.customer_state AS state,
       COUNT(*) AS delivered_orders,
       SUM(date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date)) AS late_orders,
       ROUND(100.0 * SUM(date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date))
             / COUNT(*), 1) AS late_percent
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY state
ORDER BY late_orders DESC;

SELECT COUNT(*) AS cancelled_orders
FROM orders
WHERE order_status = 'canceled';


-- SP vs RJ: actual and promised days
SELECT c.customer_state AS state,
       ROUND(AVG(julianday(o.order_delivered_customer_date)
                 - julianday(o.order_purchase_timestamp)), 1) AS avg_days,
       ROUND(AVG(julianday(o.order_estimated_delivery_date)
                 - julianday(o.order_purchase_timestamp)), 1) AS promised_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('SP', 'RJ')
GROUP BY state;


-- SP vs RJ: percent of orders taking over 30 days
SELECT c.customer_state AS state,
       ROUND(100.0 * SUM(julianday(o.order_delivered_customer_date)
                         - julianday(o.order_purchase_timestamp) > 30)
             / COUNT(*), 1) AS over_30_days_percent
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND c.customer_state IN ('SP', 'RJ')
GROUP BY state;

-- Top 10 categories by sales
SELECT COALESCE(c.product_category_name_english, 'unknown') AS category,
       COUNT(*) AS items_sold,
       ROUND(SUM(i.price), 2) AS sales
FROM items i
JOIN orders o ON i.order_id = o.order_id
JOIN products p ON i.product_id = p.product_id
LEFT JOIN categories c ON p.product_category_name = c.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY sales DESC
LIMIT 10;

-- Monthly sales
SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
       ROUND(SUM(i.price), 2) AS sales
FROM items i
JOIN orders o ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY sales DESC;