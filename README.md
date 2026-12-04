# 结构化数据查询与统计分析（MySQL）

基于公开 CC0 样例数据集，独立完成库表设计、数据导入校验与 SQL 统计分析的练习项目。

## 数据来源

- 数据集来源：[ExploreMyData — Orders](https://exploremydata.com/datasets/orders)（含配套 [customers](https://exploremydata.com/datasets/customers)、[products](https://exploremydata.com/datasets/products)）
- 许可：CC0 1.0，可自由使用与分发
- 说明：数据为合成/脱敏教学样例，非企业真实生产数据

## 环境要求

- MySQL 8.0
- 任意 MySQL 客户端（DBeaver 或命令行 `mysql`）
- 本项目未使用 Python 依赖

## 目录结构

```
sql-sales-analysis/
├── data/                  # 原始 CSV 样例数据
│   ├── customers.csv      # 客户表 1000 行
│   ├── products.csv        # 商品表 100 行
│   └── orders.csv          # 订单表 1000 行
├── sql/                   # SQL 脚本，按执行顺序编号
│   ├── 01_create_tables.sql   # 建库建表（DDL）
│   ├── 02_load_data.sql        # CSV 导入
│   ├── 03_check_integrity.sql  # 完整性与对账校验
│   ├── 04_basic_queries.sql    # 基础查询：过滤、排序
│   ├── 05_aggregate_join.sql   # 聚合分组、多表 JOIN
│   └── 06_subquery.sql         # 子查询、反连接
├── docs/
│   └── analysis_results.md # 分析口径与统计结论
└── .gitignore
```

## 表结构与关联

- **customers**：`customer_id`（主键）、`first_name`、`last_name`、`email`、`country`、`city`、`signup_date`、`plan`、`mrr`
- **products**：`sku`（主键）、`product_name`、`category`、`unit_cost`、`price`、`margin_pct`、`stock`、`rating`、`discontinued`
- **orders**：`order_id`（主键）、`customer_id`（外键 → customers）、`sku`（外键 → products）、`order_date`、`status`、`quantity`、`unit_price`、`subtotal`、`shipping`、`total`

## 复现步骤

以下命令以命令行 `mysql` 为例，可在客户端中按相同顺序逐条执行脚本。

1. **建库建表**

   ```bash
   mysql -uroot -p < sql/01_create_tables.sql
   ```

2. **导入 CSV**（按 customers → products → orders 顺序，先主表后从表）

   ```bash
   mysql --local-infile=1 -uroot -p < sql/02_load_data.sql
   ```

3. **完整性与对账校验**

   ```bash
   mysql -uroot -p < sql/03_check_integrity.sql
   ```

4. **执行分析查询**

   ```bash
   mysql -uroot -p < sql/04_basic_queries.sql
   mysql -uroot -p < sql/05_aggregate_join.sql
   mysql -uroot -p < sql/06_subquery.sql
   ```

## 统计口径

- **净成交口径**：`status IN ('delivered','shipped','processing')`；`returned`、`cancelled` 不计入销售额主指标。
- **状态分布**：按全量订单统计，不剔除任何状态。
- 金额单位与源 CSV 一致，保留两位小数。

## 主要分析内容

- 总体指标：订单量、销售额、客单价
- 状态分布、品类排行、城市排行、月度趋势
- 销量 Top10 商品、高消费 Top10 客户、复购客户
- 免运费门槛核对（`subtotal ≥ 75` 时 `shipping = 0`）
- 高于平均订单金额的订单、购买指定品类的客户、从未下单客户

完整统计结果见 [`docs/analysis_results.md`](docs/analysis_results.md)。

## 数据完整性校验结果

主键重复、外键悬空、单价与目录售价不一致、金额勾稽不一致均为 0，校验脚本见 `sql/03_check_integrity.sql`。
