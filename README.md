# Grocery supply chain analysis in SQL

An analysis of availability, supplier performance, and waste for an online grocer with 3 warehouses, using 2 years of data.

**Tools:** SQL, DuckDB, DBeaver

## Main findings

1. Since April 2026, suppliers 23, 41 and 7 have been performing very poorly, with less than 40% of deliveries arriving on time and in full, compared with 85.5% across all suppliers in 2026.
2. Products running out of shelf life cost 2.18 million over two years, which is 69% of all waste cost.
3. From June to August, products like blueberries, ice cream and lemonade sold about 35% more than forecast.

## The data

This is dummy data generated with the help of AI. It does not contain any real company data.

| Table | One row is |
|---|---|
| `fact_daily_sales` | a product, in a warehouse, on a day (2.1 million rows, one file for each year) |
| `fact_supplier_deliveries` | a delivery from a supplier |
| `fact_waste` | a waste record |
| `fact_weekly_stock` | stock at the end of a week |
| `dim_product`, `dim_supplier`, `dim_warehouse`, `dim_date` | descriptions of products, suppliers, warehouses and dates |

## SQL

These are 12 practice questions, answered in SQL using DBeaver. The questions and example queries came from a study guide. All the code is in [sql/practice_queries.sql](sql/practice_queries.sql).

### 1. How many products are in each category?

![How many products are in each category?](images/01_products_by_category.png)

### 2. Which 10 products have the highest unit price?

![Which 10 products have the highest unit price?](images/02_highest_unit_prices.png)

### 3. How many units were wasted in total?

![How many units were wasted in total?](images/03_total_units_wasted.png)

### 4. What was the revenue each year?

![What was the revenue each year?](images/04_revenue_by_year.png)

### 5. Which categories have the lowest fill rate?

![Which categories have the lowest fill rate?](images/05_fill_rate_by_category.png)

### 6. Which day of the week is busiest?

![Which day of the week is busiest?](images/06_busiest_weekday.png)

### 7. What does waste cost, by reason?

![What does waste cost, by reason?](images/07_waste_cost_by_reason.png)

### 8. Which suppliers have made no deliveries? (first 15 of 19 rows shown)

![Which suppliers have made no deliveries? (first 15 of 19 rows shown)](images/08_suppliers_with_no_deliveries.png)

### 9. How often did suppliers deliver on time and in full (OTIF)?

![How often did suppliers deliver on time and in full (OTIF)?](images/09_otif_by_year.png)

### 10. Which 3 suppliers have the lowest OTIF since April 2026?

![Which 3 suppliers have the lowest OTIF since April 2026?](images/10_worst_suppliers.png)

### 11. How does monthly waste cost compare between warehouses in 2026? (first 15 of 36 rows shown)

![How does monthly waste cost compare between warehouses in 2026? (first 15 of 36 rows shown)](images/11_monthly_waste_by_warehouse.png)

### 12. Which products sell far above forecast in summer?

![Which products sell far above forecast in summer?](images/12_summer_forecast_gaps.png)

