# shosphere_snowflakes
# ShopSphere | Retail Data Engineering Project

## Overview

ShopSphere is an end-to-end retail data engineering project built using Snowflake and SQL. The project demonstrates the implementation of a Medallion Architecture to transform raw retail datasets into structured, reliable, and analytics-ready data.

The pipeline processes customer, product, order, and order item datasets through three layers: Bronze, Silver, and Gold.

## Architecture

The project follows the Medallion Architecture:

**Bronze → Silver → Gold**

### Bronze Layer – Data Ingestion
- Loaded raw retail datasets into Snowflake.
- Preserved source data for downstream processing.
- Organised raw datasets into structured Bronze tables.

### Silver Layer – Data Transformation
- Handled missing and invalid values.
- Removed duplicate records.
- Standardised customer names and email addresses.
- Validated and transformed date fields.
- Applied data quality checks.
- Created cleaned datasets for analytical processing.

### Gold Layer – Business-Level Aggregation
- Joined customer, product, order, and order item datasets.
- Calculated gross sales, total cost, and profit.
- Aggregated product performance.
- Analysed customer purchasing behaviour.
- Summarised monthly revenue and profit.

## Technology Stack

| Technology | Purpose |
|---|---|
| Snowflake | Cloud data warehousing |
| SQL | Data transformation and querying |
| Git | Version control |
| GitHub | Source code management and documentation |

## Source Datasets

The project uses four retail datasets:

- Customers
- Products
- Orders
- Order Items

## Gold Layer Outputs

| Gold Table | Business Purpose |
|---|---|
| GOLD_SALES_SUMMARY | Detailed sales analysis |
| GOLD_PRODUCT_PERFORMANCE | Product revenue and profitability |
| GOLD_CUSTOMER_ANALYSIS | Customer spending and purchasing patterns |
| GOLD_MONTHLY_REVENUE | Monthly revenue and profit trends |

## Key Business Metrics

- Gross Sales = Quantity × Unit Price
- Total Cost = Quantity × Unit Cost
- Profit = Gross Sales − Total Cost
- Total Revenue
- Total Quantity Sold
- Monthly Revenue

## Repository Structure

```text
ShopSphere/
│
├── README.md
│
├── bronze/
│   └── bronze_ingestion.sql
│
├── silver/
│   └── silver_transformation.sql
│
└── gold/
    ├── gold_sales_summary.sql
    ├── gold_product_performance.sql
    ├── gold_customer_analysis.sql
    └── gold_monthly_revenue.sql
```

## Project Status

Bronze Layer: Completed

Silver Layer: Completed

Gold Layer: In Progress

## Author

Nzube Esther

Data Engineering Portfolio Project
