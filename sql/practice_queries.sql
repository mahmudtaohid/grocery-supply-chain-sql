-- 12 practice questions on a made-up grocery supply chain.
-- The questions and example queries came from a study guide made with help from an AI assistant.
-- Run this from the main folder of the project, using DuckDB.

-- Load the data
CREATE VIEW dim_date AS SELECT * FROM 'data/dim_date.parquet';
CREATE VIEW dim_product AS SELECT * FROM 'data/dim_product.parquet';
CREATE VIEW dim_supplier AS SELECT * FROM 'data/dim_supplier.parquet';
CREATE VIEW dim_warehouse AS SELECT * FROM 'data/dim_warehouse.parquet';
CREATE VIEW fact_supplier_deliveries AS SELECT * FROM 'data/fact_supplier_deliveries.parquet';
CREATE VIEW fact_waste AS SELECT * FROM 'data/fact_waste.parquet';
CREATE VIEW fact_weekly_stock AS SELECT * FROM 'data/fact_weekly_stock.parquet';
CREATE VIEW fact_daily_sales AS SELECT * FROM 'data/fact_daily_sales_*.parquet';

-- 1. How many products are there in each category?
SELECT category, COUNT(*) AS products
FROM dim_product
GROUP BY category
ORDER BY category;

-- 2. Which 10 products have the highest unit price?
SELECT product_name, category, unit_price
FROM dim_product
ORDER BY unit_price DESC, product_name
LIMIT 10;

-- 3. How many units were wasted in total?
SELECT SUM(units_wasted) AS units_wasted
FROM fact_waste;

-- 4. What was the revenue in each year? Revenue is units_delivered × unit_price.
SELECT d.year, ROUND(SUM(f.units_delivered * f.unit_price), 0) AS revenue
FROM fact_daily_sales f
JOIN dim_date d ON d.date = f.date
GROUP BY d.year
ORDER BY d.year;

-- 5. What is the fill rate of each category? Fill rate is units delivered as a percentage of units ordered.
SELECT p.category,
       ROUND(100.0 * SUM(f.units_delivered) / SUM(f.units_ordered), 2) AS fill_rate
FROM fact_daily_sales f
JOIN dim_product p ON p.product_id = f.product_id
GROUP BY p.category
ORDER BY fill_rate;

-- 6. Which weekday has the highest average daily orders? Add up units for each date first, then average by weekday.
WITH daily AS (
  SELECT date, SUM(units_ordered) AS units
  FROM fact_daily_sales
  GROUP BY date
)
SELECT d.weekday_name, ROUND(AVG(daily.units), 0) AS avg_units
FROM daily
JOIN dim_date d ON d.date = daily.date
GROUP BY d.weekday_name, d.weekday_number
ORDER BY avg_units DESC;

-- 7. What did waste cost for each reason? Cost is units_wasted × unit_cost.
SELECT reason, ROUND(SUM(units_wasted * unit_cost), 0) AS waste_cost
FROM fact_waste
GROUP BY reason
ORDER BY waste_cost DESC;

-- 8. Which suppliers have never delivered anything? Use LEFT JOIN.
SELECT s.supplier_id, s.supplier_name
FROM dim_supplier s
LEFT JOIN fact_supplier_deliveries f ON f.supplier_id = s.supplier_id
WHERE f.supplier_id IS NULL
ORDER BY s.supplier_id;

-- 9. What percentage of deliveries were on time and in full (OTIF) in each year?
SELECT d.year,
       ROUND(100.0 * SUM(CASE WHEN f.received_date <= f.promised_date
                       AND f.units_received >= f.units_ordered THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS otif_pct
FROM fact_supplier_deliveries f
JOIN dim_date d ON d.date = f.promised_date
GROUP BY d.year
ORDER BY d.year;

-- 10. Which 3 suppliers had the lowest OTIF from April 2026 onwards?
SELECT f.supplier_id,
       ROUND(100.0 * SUM(CASE WHEN f.received_date <= f.promised_date
                       AND f.units_received >= f.units_ordered THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS otif_pct
FROM fact_supplier_deliveries f
WHERE f.promised_date >= '2026-04-01'
GROUP BY f.supplier_id
ORDER BY otif_pct
LIMIT 3;

-- 11. Show the monthly waste cost for each warehouse in 2026. Which warehouse has a problem, and when?
SELECT d.year_month, w.warehouse_name,
       ROUND(SUM(f.units_wasted * f.unit_cost), 0) AS waste_cost
FROM fact_waste f
JOIN dim_date d ON d.date = f.date
JOIN dim_warehouse w ON w.warehouse_id = f.warehouse_id
WHERE d.year = 2026
GROUP BY d.year_month, w.warehouse_name
ORDER BY d.year_month, w.warehouse_name;

-- 12. In June to August, which product types were forecast too low? Show actual orders as a percentage of forecast, highest first, top 7.
SELECT p.product_type,
       ROUND(100.0 * SUM(f.units_ordered) / SUM(f.forecast_units), 1) AS pct_of_forecast
FROM fact_daily_sales f
JOIN dim_product p ON p.product_id = f.product_id
JOIN dim_date d ON d.date = f.date
WHERE d.month_number BETWEEN 6 AND 8
GROUP BY p.product_type
ORDER BY pct_of_forecast DESC
LIMIT 7;
