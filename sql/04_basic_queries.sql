-- =============================================================
-- 分析查询 · 第一层：基础查询（单表 orders：浏览、过滤、排序）
-- =============================================================

USE sales_analysis;

-- 1. 浏览订单明细（前 20 条，按日期排序）
SELECT order_id, customer_id, sku, order_date, status, quantity, unit_price, total
FROM orders
ORDER BY order_date
LIMIT 20;

-- 2. 筛选已成交订单（status = delivered），按日期排序
SELECT order_id, customer_id, sku, order_date, quantity, total
FROM orders
WHERE status = 'delivered'
ORDER BY order_date;

-- 3. 订单总额 Top 10（由高到低）
SELECT order_id, customer_id, sku, status, total
FROM orders
ORDER BY total DESC
LIMIT 10;
