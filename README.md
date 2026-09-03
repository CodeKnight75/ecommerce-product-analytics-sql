# E-Commerce Product & Customer Analytics using SQL

## Overview
A Product/Business Analytics project using SQL to analyse e-commerce orders, customers, products, payments and reviews from the **Olist Brazilian E-Commerce Public Dataset**.

The project focuses on practical product and business questions: revenue trends, category performance, customer retention, geography, payment behaviour and customer ratings.

## Dataset
**Olist Brazilian E-Commerce Public Dataset**  
Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains roughly 100K orders from a Brazilian e-commerce marketplace, with relational tables covering customers, orders, order items, products, payments, reviews and sellers.

## Tools
- SQL
- SQLite
- DB Browser for SQLite (optional)

## Business Questions
1. How does monthly revenue change over time?
2. Which product categories generate the most revenue?
3. What is the average order value?
4. What percentage of customers place more than one order?
5. Which customer states contribute the most revenue?
6. How do payment methods differ in usage and average payment value?
7. Which categories have the strongest customer ratings?
8. Which categories combine high revenue with strong ratings?
9. What does month-on-month revenue growth look like?

## Key Findings

| Metric | Result |
|---|---:|
| Revenue analysed | BRL 15,735,527.03 |
| Average Order Value | BRL 160.24 |
| Repeat Customer Rate | 3.04% |
| Top Revenue Category | health_beauty |
| Top Category Revenue | BRL 1,437,665.78 |
| Highest Revenue State | SP |
| Highest Revenue State Contribution | 37.4% |

### Product / Business Insights

**1. Category concentration**  
Health & Beauty generated approximately **BRL 1,437,666** in analysed revenue, making it the highest-revenue category in the dataset.

**2. Geographic concentration**  
São Paulo (SP) contributed approximately **37.4%** of analysed revenue, indicating a strong concentration of marketplace demand in the state.

**3. Customer retention opportunity**  
Only **3.04%** of customers placed more than one order. This suggests meaningful scope for retention, repeat-purchase and lifecycle initiatives.

**4. Payment behaviour**  
Credit cards accounted for the largest payment volume and total payment value, with **76,505 distinct orders** and approximately **BRL 12,542,084** in recorded payment value.

## SQL Skills Demonstrated
- SELECT / WHERE
- GROUP BY / HAVING
- ORDER BY
- Aggregate functions
- CASE WHEN
- INNER / LEFT JOIN
- Subqueries
- Common Table Expressions (CTEs)
- Date extraction
- Window functions (`LAG`)
- Business metric calculation

## Repository Structure

```text
sql/
├── 01_schema.sql
└── 02_analysis.sql

results/
├── monthly_revenue.csv
├── top_categories.csv
├── revenue_by_state.csv
├── payment_methods.csv
└── category_ratings.csv

README.md
CV_notes.md
```

## How to Reproduce
1. Download the Olist dataset from Kaggle.
2. Import the CSV files into a SQLite database using `sql/01_schema.sql`.
3. Run `sql/02_analysis.sql`.
4. Compare the generated outputs with the saved result CSVs.

The saved results were generated directly from the downloaded dataset used for this project.

## Notes
Revenue calculations use item price plus freight value and exclude orders marked `canceled` or `unavailable`. The first and final calendar months in the dataset are partial months, so their month-on-month changes should be interpreted cautiously.
