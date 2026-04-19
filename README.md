# Amazon Sales Analysis — Advanced SQL Project

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-blue) ![Status](https://img.shields.io/badge/Status-Completed-success)

## Overview
End-to-end SQL analytics project on Amazon sales data — 45,000+ rows across 9 tables, solving 22 real business problems.

## Schema
| Table | Rows | Description |
|---|---|---|
| customers | 1,000 | Profiles across 10 Indian states |
| sellers | 10 | Seller accounts |
| category | 9 | Product categories |
| products | 30 | Products with price and COGS |
| orders | 8,000 | Orders from 2022–2024 |
| order_items | 19,973 | Line items per order |
| payments | 8,000 | Payment status |
| shippings | 8,000 | Delivery and return tracking |
| inventory | 90 | Stock levels per warehouse |

## 22 Business Problems Solved
| # | Problem | Concept |
|---|---|---|
| Q1 | Top 5 products by revenue | JOIN, GROUP BY, SUM |
| Q2 | Top 5 customers by orders | COUNT, JOIN |
| Q3 | Revenue by category | 3-table JOIN |
| Q4 | Average Order Value | CTE, AVG |
| Q5 | Monthly revenue trend | DATE_TRUNC |
| Q6 | Orders not delivered | WHERE filter |
| Q7 | Top sellers by revenue | Aggregation |
| Q8 | Low inventory products | Threshold filter |
| Q9 | Payment success rate | CASE WHEN |
| Q10 | High-value customers top 10% | NTILE(), window fn |
| Q11 | Return rate by product | IS NOT NULL, ratio |
| Q12 | Revenue by state and city | Multi-col GROUP BY |
| Q13 | Inactive customers churn | HAVING, INTERVAL |
| Q14 | Popular order time slots | EXTRACT(HOUR) |
| Q15 | Profit margin per product | Arithmetic |
| Q16 | Most returned categories | 4-table JOIN |
| Q17 | Shipping provider performance | CASE WHEN ratio |
| Q18 | Top product per seller | RANK() OVER PARTITION BY |
| Q19 | Month-over-Month growth | LAG(), window fn |
| Q20 | Customer cohort retention | CTE, conditional agg |
| Q21 | Revenue contribution % | SUM() OVER, running total |
| Q22 | Stored procedure sales report | PL/pgSQL, PROCEDURE |

## SQL Concepts Used
- CTEs, Window Functions (RANK, NTILE, LAG, SUM OVER)
- Multi-table JOINs (up to 4 tables)
- CASE WHEN conditional aggregation
- Date functions (DATE_TRUNC, EXTRACT, INTERVAL)
- Stored Procedures (PL/pgSQL)
- Cohort analysis

## Setup
```bash
psql postgres -c "CREATE DATABASE amazon_db;"
psql amazon_db
-- then run \copy commands for each CSV
psql amazon_db -f queries/amazon_analysis.sql
```

## Tech Stack
PostgreSQL · psql · SQL · PL/pgSQL · Git

## Author
**Rishabh Verma** — Aspiring Data Analyst
