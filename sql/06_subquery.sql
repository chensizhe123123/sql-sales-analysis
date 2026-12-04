-- =============================================================
-- 分析查询 · 第三层：子查询
-- 类型：标量子查询、IN 子查询、NOT EXISTS 反连接、关联子查询
-- =============================================================

USE sales_analysis;

-- 13. 金额高于全部订单平均金额的订单（标量子查询取 AVG）
SELECT order_id, customer_id, sku, status, total
FROM orders
WHERE total > (SELECT AVG(total) FROM orders)
ORDER BY total DESC;

-- 13b. 高于平均金额的订单数量
SELECT COUNT(*) AS above_avg_orders
FROM orders
WHERE total > (SELECT AVG(total) FROM orders);

-- 14. 购买过 Electronics 品类的客户名单（IN 子查询）
SELECT DISTINCT c.customer_id, c.first_name, c.last_name, c.city
FROM customers c
WHERE c.customer_id IN (
  SELECT o.customer_id
  FROM orders o
  JOIN products p ON o.sku = p.sku
  WHERE p.category = 'Electronics'
)
ORDER BY c.customer_id;

-- 15. 从未下单的客户（NOT EXISTS 反连接）
SELECT c.customer_id, c.first_name, c.last_name, c.city
FROM customers c
WHERE NOT EXISTS (
  SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- 15b. 从未下单客户数量
SELECT COUNT(*) AS no_order_customers
FROM customers c
WHERE NOT EXISTS (
  SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
);

-- 16. 各品类销量第一的商品（关联子查询 + 分组聚合）
SELECT p.category, p.sku, p.product_name, SUM(o.quantity) AS qty
FROM orders o
JOIN products p ON o.sku = p.sku
GROUP BY p.category, p.sku, p.product_name
HAVING SUM(o.quantity) = (
  SELECT MAX(qty) FROM (
    SELECT p2.category, p2.sku, SUM(o2.quantity) AS qty
    FROM orders o2
    JOIN products p2 ON o2.sku = p2.sku
    GROUP BY p2.category, p2.sku
  ) x
  WHERE x.category = p.category
)
ORDER BY p.category;
