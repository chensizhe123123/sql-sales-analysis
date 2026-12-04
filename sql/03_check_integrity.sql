-- =============================================================
-- 数据完整性与对账校验
-- 检查项：行数、主键唯一、外键完整、单价对账、金额勾稽
-- 预期：除行数外，所有 bad 列均为 0
-- =============================================================

USE sales_analysis;

-- 1. 各表行数
SELECT 'row_count' AS check_item, 'customers' AS tbl, COUNT(*) AS cnt FROM customers
UNION ALL SELECT 'row_count', 'products', COUNT(*) FROM products
UNION ALL SELECT 'row_count', 'orders',   COUNT(*) FROM orders;

-- 2. 主键重复
SELECT 'pk_dup_customers' AS check_item, COUNT(*) AS bad
FROM (SELECT customer_id FROM customers GROUP BY customer_id HAVING COUNT(*)>1) t
UNION ALL
SELECT 'pk_dup_products', COUNT(*)
FROM (SELECT sku FROM products GROUP BY sku HAVING COUNT(*)>1) t
UNION ALL
SELECT 'pk_dup_orders', COUNT(*)
FROM (SELECT order_id FROM orders GROUP BY order_id HAVING COUNT(*)>1) t;

-- 3. 外键悬空（订单关联不到客户/商品）
SELECT 'fk_customer_missing' AS check_item, COUNT(*) AS bad
FROM orders o LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'fk_sku_missing', COUNT(*)
FROM orders o LEFT JOIN products p ON o.sku = p.sku
WHERE p.sku IS NULL;

-- 4. 订单单价与商品目录售价对账
SELECT 'price_mismatch' AS check_item, COUNT(*) AS bad
FROM orders o LEFT JOIN products p ON o.sku = p.sku
WHERE ABS(o.unit_price - p.price) > 0.001;

-- 5. 金额勾稽：subtotal = 数量 × 单价；total = subtotal + 运费
SELECT 'subtotal_mismatch' AS check_item, COUNT(*) AS bad
FROM orders WHERE ABS(subtotal - quantity*unit_price) > 0.001
UNION ALL
SELECT 'total_mismatch', COUNT(*)
FROM orders WHERE ABS(total - (subtotal+shipping)) > 0.001;
