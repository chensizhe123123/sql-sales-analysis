-- =============================================================
-- 导入三张 CSV 到 sales_analysis
-- 顺序：customers -> products -> orders（外键依赖，先主表后从表）
-- 运行：mysql --local-infile=1 -uroot -p < 02_load_data.sql
-- =============================================================

USE sales_analysis;

-- 客户表
LOAD DATA LOCAL INFILE 'D:/projects/sql-sales-analysis/data/customers.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, first_name, last_name, email, country, city, signup_date, plan, mrr);

-- 商品表（discontinued 由 true/false 文本转为布尔值）
LOAD DATA LOCAL INFILE 'D:/projects/sql-sales-analysis/data/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(sku, product_name, category, unit_cost, price, margin_pct, stock, rating, @discontinued)
SET discontinued = (@discontinued = 'true');

-- 订单表
LOAD DATA LOCAL INFILE 'D:/projects/sql-sales-analysis/data/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, sku, order_date, status, quantity, unit_price, subtotal, shipping, total);
