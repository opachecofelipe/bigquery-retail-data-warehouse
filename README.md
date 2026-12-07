# Retail Data Warehouse in BigQuery: Driving Revenue Growth

A layered data warehouse built in **Google BigQuery (Sandbox)** for a mid-sized retail case study, followed by five SQL analyses that turn the warehouse into revenue recommendations.

> **Context:** individual assignment from the Higher Diploma in Science in Data Analytics (NFQ Level 8) at City College Dublin. The source data is a small, synthetic retail dataset supplied for the course (5 customers, 11 products, 1,005 orders, Q1 2025). It is **not included** in this repository. The findings illustrate a method; they are not statistically representative.

## What this project shows

- Designing a warehouse in layers: **raw staging → clean staging → dimensional warehouse → data mart**
- A **star schema** with `fact_sales` at order-line grain and seven dimensions (`dim_date`, `dim_customer`, `dim_product`, `dim_category`, `dim_store`, `dim_channel`, `dim_payment`)
- Data quality checks in SQL: orphan keys, duplicates (`QUALIFY ROW_NUMBER()`), missing dimension keys
- A reusable data mart view (`vw_sales_summary`) for BI tools
- Business analysis in SQL: window functions, CTEs, `NTILE` segmentation, shares of total

## Repository structure

| Path | Content |
|---|---|
| `sql/01_staging_layers.sql` | Raw staging and clean staging tables, with integrity checks |
| `sql/02_dimensions_and_fact.sql` | Dimension tables and `fact_sales` |
| `sql/03_data_mart_view.sql` | `vw_sales_summary` data mart view |
| `sql/04_insight_queries.sql` | The five analytical queries |
| `results/` | Query outputs as CSV (customer names and emails removed) |
| `images/` | Charts used in the write-up |

Replace `YOUR_PROJECT_ID` in the SQL files with your own BigQuery project. The scripts expect source tables loaded into a `retail_stg_raw` dataset.

## A modelling decision worth noting

Online orders had `store_id = 0`, which matched no store. Rather than dropping those rows, I modelled `0` as an **"Online Store"** member of `dim_store` and rebuilt `fact_sales`. After that, every missing-key check returned zero and no revenue was lost.

## Key findings (Q1 2025, 1,005 orders, EUR 1.47M)

| Insight | Finding |
|---|---|
| Revenue trend | Revenue fell from EUR 509k (Jan) to EUR 472k (Mar). March had the **most orders (355)** but the **lowest average order value (EUR 1,330)**, so volume alone did not drive revenue. |
| Channels | In-store 59.7% of revenue, online 40.3%. Average order value and basket size are almost identical, so online customers are as valuable. |
| Categories | Electronics is **62.3%** of revenue (an opportunity for bundling, and a concentration risk). |
| Customers | Tiering works technically, but with only five customers it is a **proof of concept**, not a real segmentation. |
| Stores | Galway Shopping Plaza leads physical stores (EUR 310k, highest average order value). |

![Monthly revenue](images/fig1.png)
![Channel performance](images/fig2.png)
![Revenue by category](images/fig3.png)

## Limitations

- Small synthetic dataset and a single quarter, so no seasonality or statistical testing.
- No orchestration: tables are rebuilt with `CREATE OR REPLACE`. Incremental loads and scheduling are listed below as next steps.

## Possible next steps

- Connect the data mart to Looker Studio for self-service dashboards
- Schedule monthly refreshes with BigQuery scheduled queries
- Try BigQuery ML for churn or lifetime-value models on a larger dataset

## Tools

BigQuery (Sandbox), SQL (CTEs, window functions), dimensional modelling.
