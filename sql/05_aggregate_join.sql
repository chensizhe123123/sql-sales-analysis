-- =============================================================
-- 分析查询 · 第二层：聚合分组 + 多表 JOIN
-- 口径：主指标按净成交统计，排除 returned / cancelled；
--       净成交状态集合 = delivered, shipped, processing
-- =============================================================

USE sales_analysis;

-- 4. 总体指标：总订单量、总销售额、客单价（净成交）
SELECT
  COUNT(*)            AS total_orders,
  ROUND(SUM(total),2) AS total_revenue,
  ROUND(AVG(total),2) AS avg_order_value
FROM orders
WHERE status IN ('delivered','shipped','processing');

-- 5. 订单状态分布（全量）：各状态单量、销售额及占比
SELECT
  status,
  COUNT(*) AS order_cnt,
  ROUND(SUM(total),2) AS revenue,
  ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER (),1) AS order_pct,
  ROUND(SUM(total)*100.0/SUM(SUM(total)) OVER (),1) AS revenue_pct
FROM orders
GROUP BY status
ORDER BY order_cnt DESC;

-- 6. 品类销售排行（JOIN products，净成交）
SELECT
  p.category,
  SUM(o.quantity)     AS qty,
  ROUND(SUM(o.total),2) AS revenue
FROM orders o
JOIN products p ON o.sku = p.sku
WHERE o.status IN ('delivered','shipped','processing')
GROUP BY p.category
ORDER BY revenue DESC;

-- 7. 城市销售排行（JOIN customers，净成交）
SELECT
  c.city,
  COUNT(*)            AS order_cnt,
  ROUND(SUM(o.total),2) AS revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status IN ('delivered','shipped','processing')
GROUP BY c.city
ORDER BY revenue DESC;

-- 8. 月度销售趋势（净成交）
SELECT
  DATE_FORMAT(order_date,'%Y-%m') AS ym,
  COUNT(*)            AS order_cnt,
  ROUND(SUM(total),2) AS revenue
FROM orders
WHERE status IN ('delivered','shipped','processing')
GROUP BY ym
ORDER BY ym;

-- 9. 销量 Top10 商品（JOIN products，按销量求和）
SELECT
  p.sku,
  p.product_name,
  p.category,
  SUM(o.quantity)       AS qty,
  ROUND(SUM(o.total),2) AS revenue
FROM orders o
JOIN products p ON o.sku = p.sku
WHERE o.status IN ('delivered','shipped','processing')
GROUP BY p.sku, p.product_name, p.category
ORDER BY qty DESC
LIMIT 10;

-- 10. 高消费 Top10 客户（JOIN customers，按消费总额）
SELECT
  c.customer_id,
  c.first_name,
  c.last_name,
  c.city,
  COUNT(*)            AS order_cnt,
  ROUND(SUM(o.total),2) AS spend
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status IN ('delivered','shipped','processing')
GROUP BY c.customer_id, c.first_name, c.last_name, c.city
ORDER BY spend DESC
LIMIT 10;

-- 11. 复购客户：下单次数 ≥ 2（按全量订单统计下单频次）
SELECT
  customer_id,
  COUNT(*) AS order_cnt
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 2
ORDER BY order_cnt DESC;

-- 11b. 复购客户总数
SELECT COUNT(*) AS repeat_customers
FROM (
  SELECT customer_id
  FROM orders
  GROUP BY customer_id
  HAVING COUNT(*) >= 2
) t;

-- 12. 免运费门槛核对：subtotal ≥ 75 时 shipping 应为 0
SELECT
  CASE WHEN subtotal >= 75 THEN 'subtotal>=75' ELSE 'subtotal<75' END AS band,
  COUNT(*) AS order_cnt,
  ROUND(AVG(shipping),2) AS avg_shipping,
  SUM(CASE WHEN shipping = 0 THEN 1 ELSE 0 END) AS free_ship_cnt
FROM orders
GROUP BY band;
