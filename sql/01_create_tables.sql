-- =============================================================
-- 结构化数据查询与统计分析：建库建表 DDL
-- 字符集 utf8mb4；外键：orders.customer_id -> customers.customer_id
--                       orders.sku         -> products.sku
-- =============================================================

CREATE DATABASE IF NOT EXISTS sales_analysis
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;

USE sales_analysis;

-- 客户表
CREATE TABLE IF NOT EXISTS customers (
  customer_id  INT          PRIMARY KEY,
  first_name   VARCHAR(50)  NOT NULL,
  last_name    VARCHAR(50)  NOT NULL,
  email        VARCHAR(100) NOT NULL,
  country      VARCHAR(50),
  city         VARCHAR(50),
  signup_date  DATE,
  plan         VARCHAR(20),
  mrr          DECIMAL(10,2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 商品表
CREATE TABLE IF NOT EXISTS products (
  sku           VARCHAR(20)   PRIMARY KEY,
  product_name  VARCHAR(100)  NOT NULL,
  category      VARCHAR(50),
  unit_cost     DECIMAL(10,2),
  price         DECIMAL(10,2),
  margin_pct    DECIMAL(5,1),
  stock         INT,
  rating        DECIMAL(3,1),
  discontinued  BOOLEAN
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 订单表
CREATE TABLE IF NOT EXISTS orders (
  order_id     INT          PRIMARY KEY,
  customer_id  INT          NOT NULL,
  sku          VARCHAR(20)  NOT NULL,
  order_date   DATE,
  status       VARCHAR(20),
  quantity     INT,
  unit_price   DECIMAL(10,2),
  subtotal     DECIMAL(10,2),
  shipping     DECIMAL(10,2),
  total        DECIMAL(10,2),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (sku)         REFERENCES products(sku)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
