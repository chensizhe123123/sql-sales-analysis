# 分析结论

> 数据集为公开 CC0 合成/脱敏教学样例，金额单位与源 CSV 一致，保留两位小数。
> 对应查询脚本见 `sql/04_basic_queries.sql`、`sql/05_aggregate_join.sql`、`sql/06_subquery.sql`。

## 1. 数据规模

| 表 | 数据行数 |
|---|---|
| customers | 1000 |
| products | 100 |
| orders | 1000 |

## 2. 统计口径

- **净成交口径**：`status IN ('delivered','shipped','processing')`；`returned`、`cancelled` 不计入销售额主指标。
- **状态分布**：按全量订单统计，不剔除任何状态。
- 同一指标在不同查询中的口径已在脚本注释中标明。

## 3. 订单总体（净成交）

| 指标 | 数值 |
|---|---|
| 净成交订单量 | 733 |
| 净成交销售额 | 600769.64 |
| 客单价（平均订单金额） | 819.60 |

## 4. 订单状态分布（全量）

| 状态 | 订单数 | 销售额 |
|---|---|---|
| delivered | 503 | 426092.57 |
| cancelled | 144 | 123709.60 |
| returned | 123 | 101701.59 |
| processing | 118 | 79297.01 |
| shipped | 112 | 95380.06 |

## 5. 品类销售排行（净成交）

| 品类 | 销量 | 销售额 |
|---|---|---|
| Accessories | 485 | 138054.49 |
| Electronics | 561 | 133888.43 |
| Home | 498 | 124640.58 |
| Audio | 490 | 107124.93 |
| Office | 535 | 97061.21 |

## 6. 城市销售 Top10（净成交）

| 城市 | 订单数 | 销售额 |
|---|---|---|
| Austin | 35 | 34094.79 |
| Auckland | 29 | 32856.27 |
| Tokyo | 37 | 30207.85 |
| Seattle | 28 | 29894.27 |
| Munich | 37 | 27507.18 |
| Amsterdam | 23 | 27305.30 |
| Toronto | 28 | 26817.47 |
| Cape Town | 33 | 24900.41 |
| Sydney | 29 | 24593.13 |
| Chicago | 24 | 24258.38 |

## 7. 销量 Top10 商品（净成交）

| SKU | 商品名 | 销量 | 销售额 |
|---|---|---|---|
| SKU-1048 | Foot Rest Lite | 77 | 9437.89 |
| SKU-1031 | Portable SSD Signature | 76 | 20001.68 |
| SKU-1020 | Cable Organizer Field | 70 | 27699.00 |
| SKU-1009 | Desk Lamp Pro | 67 | 15194.26 |
| SKU-1019 | Notebook Set Signature | 65 | 28480.40 |
| SKU-1022 | Studio Microphone Max | 64 | 13504.00 |
| SKU-1003 | USB-C Hub Max | 60 | 21919.20 |
| SKU-1002 | Mechanical Keyboard Classic | 58 | 10902.26 |
| SKU-1004 | Laptop Stand Max | 57 | 19942.59 |
| SKU-1055 | Portable SSD Lite | 56 | 3760.15 |

## 8. 高消费 Top10 客户（净成交）

| 客户 ID | 姓名 | 城市 | 订单数 | 消费总额 |
|---|---|---|---|---|
| 1144 | Kathleen Cruz | Berlin | 3 | 5629.14 |
| 1327 | Jonathan Cox | Austin | 4 | 5082.16 |
| 1552 | Chloe Jackson | Amsterdam | 4 | 4940.05 |
| 1915 | Ronald Rivera | Berlin | 5 | 4901.08 |
| 1156 | Robert Flores | Warsaw | 2 | 4580.25 |
| 1586 | Eric Cook | Tokyo | 3 | 4443.60 |
| 1922 | Scott Jackson | Milan | 3 | 4400.68 |
| 1731 | Debra Gonzalez | Chicago | 3 | 4308.66 |
| 1305 | Samuel Kelly | Sydney | 3 | 4041.09 |
| 1127 | Laura Cruz | Boston | 4 | 3992.52 |

## 9. 客户下单情况

| 指标 | 数值 |
|---|---|
| 复购客户（下单 ≥2 次，全量订单） | 259 |
| 从未下单客户 | 373 |
| 金额高于全部订单平均金额的订单 | 415 |
| 购买过 Electronics 品类的客户 | 187 |

## 10. 免运费门槛核对

源数据规则：`subtotal ≥ 75` 时 `shipping = 0`。

| 分段 | 订单数 | 平均运费 | 免运费订单数 |
|---|---|---|---|
| subtotal ≥ 75 | 934 | 0.00 | 934 |
| subtotal < 75 | 66 | 9.20 | 0 |

## 11. 数据完整性校验结果

校验脚本：`sql/03_check_integrity.sql`。

| 检查项 | 异常数 |
|---|---|
| 主键重复 | 0 |
| 外键悬空（客户 / 商品） | 0 / 0 |
| 订单单价与商品目录售价不一致 | 0 |
| subtotal = 数量 × 单价 不一致 | 0 |
| total = subtotal + 运费 不一致 | 0 |
