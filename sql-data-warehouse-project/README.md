
# High-Level Architecture

The following diagram illustrates the overall architecture of the data warehouse, including data sources, data ingestion, transformation layers, and data flow.

![High-Level Architecture](./high_level_architecture.png)

---

# Gold Layer – Business Analysis

## Project Overview

The Gold Layer contains business-ready views designed using a Star Schema.

It consists of three views:

- `gold.dim_customers` – Customer information and demographics.
- `gold.dim_products` – Current product information and categories.
- `gold.fact_sales` – Sales transactions and order details.

**Schema:** Star Schema

**Data Sources:** CRM and ERP

**SQL:** PostgreSQL

---

## Business Questions & SQL Queries

### 1. What are the total sales, total quantity sold, and total number of orders?

```sql
SELECT
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_quantity_sold,
    COUNT(DISTINCT order_number) AS total_orders
FROM gold.fact_sales;
```

### 2. Which countries generate the highest sales revenue?

```sql
SELECT
    cu.country,
    SUM(fs.sales_amount) AS total_sales,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers cu
    ON fs.customer_sk = cu.customer_sk
GROUP BY cu.country
ORDER BY total_sales DESC;
```

### 3. Which product categories generate the highest sales?

```sql
SELECT
    pr.category,
    SUM(fs.sales_amount) AS total_sales,
    SUM(fs.quantity) AS total_quantity_sold
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products pr
    ON fs.product_sk = pr.product_sk
GROUP BY pr.category
ORDER BY total_sales DESC;
```

### 4. Which are the top 10 best-selling products by revenue?

```sql
SELECT
    pr.product_name,
    SUM(fs.sales_amount) AS total_sales,
    SUM(fs.quantity) AS total_quantity_sold
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products pr
    ON fs.product_sk = pr.product_sk
GROUP BY pr.product_name
ORDER BY total_sales DESC
LIMIT 10;
```

### 5. Which are the top 10 customers based on total spending?

```sql
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    SUM(fs.sales_amount) AS total_spending,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers cu
    ON fs.customer_sk = cu.customer_sk
GROUP BY
    cu.customer_id,
    cu.first_name,
    cu.last_name
ORDER BY total_spending DESC
LIMIT 10;
```

### 6. How do monthly sales trends change over time?

```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS sales_month,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT order_number) AS total_orders
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY sales_month
ORDER BY sales_month;
```

### 7. Which product lines generate the highest revenue?

```sql
SELECT
    pr.product_line,
    SUM(fs.sales_amount) AS total_sales,
    SUM(fs.quantity) AS total_quantity_sold
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products pr
    ON fs.product_sk = pr.product_sk
GROUP BY pr.product_line
ORDER BY total_sales DESC;
```

### 8. What is the average order value (AOV)?

```sql
WITH order_totals AS (
    SELECT
        order_number,
        SUM(sales_amount) AS order_total
    FROM gold.fact_sales
    GROUP BY order_number
)
SELECT
    ROUND(AVG(order_total), 2) AS average_order_value,
    ROUND(SUM(order_total), 2) AS total_revenue,
    COUNT(*) AS total_orders
FROM order_totals;
```

### 9. Which customers generate the highest revenue by gender?

```sql
SELECT
    cu.gender,
    SUM(fs.sales_amount) AS total_sales,
    COUNT(DISTINCT cu.customer_id) AS total_customers,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers cu
    ON fs.customer_sk = cu.customer_sk
GROUP BY cu.gender
ORDER BY total_sales DESC;
```

### 10. What is the average shipping time in days?

```sql
SELECT
    ROUND(
        AVG(ship_date - order_date),
        2
    ) AS average_shipping_days
FROM gold.fact_sales
WHERE order_date IS NOT NULL
    AND ship_date IS NOT NULL;
```

### 11. Which orders were shipped after their due date?

```sql
SELECT
    order_number,
    order_date,
    ship_date,
    due_date,
    ship_date - due_date AS delay_days
FROM gold.fact_sales
WHERE ship_date > due_date
ORDER BY delay_days DESC;
```

### 12. Which product categories have the highest average selling price?

```sql
SELECT
    pr.category,
    ROUND(AVG(fs.unit_price), 2) AS average_selling_price,
    SUM(fs.quantity) AS total_quantity_sold
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products pr
    ON fs.product_sk = pr.product_sk
GROUP BY pr.category
ORDER BY average_selling_price DESC;
```

---

## Key Business Insights

These SQL queries help businesses:

- Analyze overall sales performance and revenue.
- Identify high-performing countries and product categories.
- Identify top customers and best-selling products.
- Understand monthly sales trends.
- Compare revenue across product lines.
- Calculate Average Order Value (AOV).
- Understand customer demographics.
- Monitor shipping performance and delivery delays.
- Evaluate product pricing performance.

---

## Conclusion

The Gold Layer transforms cleaned Silver Layer data into business-ready views using a Star Schema.

These views provide a foundation for SQL-based business analysis, reporting, and Power BI dashboard development.
