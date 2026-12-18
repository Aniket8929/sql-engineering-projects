/*
=============================================================================
    DATA QUALITY CHECKS
=============================================================================

    Purpose:
        Validate Silver and Gold Layer data quality.

    Execution:
        Run after Silver and Gold loads.

    Expected Results:
        1. Duplicate checks       -> 0 rows
        2. Data quality checks    -> 0 rows
        3. Standardized values    -> Valid distinct values
        4. Reconciliation checks  -> Matching counts and revenue

=============================================================================
*/


/*
=============================================================================
    SILVER LAYER : DATA QUALITY CHECKS
=============================================================================
*/

-- 1. Check duplicate customer IDs (Expected: 0 rows)

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM silver.crm_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 2. Check unwanted spaces in customer names (Expected: 0 rows)

SELECT *
FROM silver.crm_customers
WHERE first_name <> TRIM(first_name)
   OR last_name <> TRIM(last_name);


-- 3. Check incorrect product date order (Expected: 0 rows)

SELECT *
FROM silver.crm_products
WHERE end_date < start_date;


-- 4. Check NULL or negative product cost (Expected: 0 rows)

SELECT *
FROM silver.crm_products
WHERE cost IS NULL
   OR cost < 0;


-- 5. Check invalid sales date order (Expected: 0 rows)

SELECT *
FROM silver.crm_sales
WHERE order_date > ship_date
   OR ship_date > due_date
   OR order_date IS NULL;


-- 6. Check incorrect sales amount (Expected: 0 rows)

SELECT *
FROM silver.crm_sales
WHERE sales_amount <> quantity * unit_price
   OR sales_amount IS NULL
   OR quantity IS NULL
   OR unit_price IS NULL
   OR sales_amount <= 0;


-- 7. Check invalid customer birthdates (Expected: 0 rows)

SELECT *
FROM silver.erp_customer_birthdate_gender
WHERE birth_date > CURRENT_DATE
   OR birth_date < DATE '1920-01-01';


/*
=============================================================================
    SILVER LAYER : STANDARDIZED VALUES
=============================================================================
*/

-- 8. Check distinct customer genders

SELECT DISTINCT
    gender
FROM silver.crm_customers
ORDER BY gender;


-- 9. Check distinct marital statuses

SELECT DISTINCT
    marital_status
FROM silver.crm_customers
ORDER BY marital_status;


-- 10. Check distinct customer countries

SELECT DISTINCT
    country
FROM silver.erp_customer_country
ORDER BY country;


-- 11. Check distinct product lines

SELECT DISTINCT
    product_line
FROM silver.crm_products
ORDER BY product_line;


/*
=============================================================================
    GOLD LAYER : DATA QUALITY CHECKS
=============================================================================
*/

-- 12. Check duplicate customer IDs in dimension table (Expected: 0 rows)

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 13. Check duplicate product keys (Expected: 0 rows)

SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;


-- 14. Check orphan keys in fact table (Expected: 0 rows)

SELECT *
FROM gold.fact_sales
WHERE product_sk IS NULL
   OR customer_sk IS NULL;


-- 15. Check products without a matching ERP category (Expected: 0 rows)

SELECT *
FROM gold.dim_products
WHERE category = 'n/a';


/*
=============================================================================
    GOLD LAYER : DATA RECONCILIATION
=============================================================================
*/

-- 16. Compare Silver and Gold fact table row counts

SELECT
    (SELECT COUNT(*)
     FROM silver.crm_sales) AS silver_rows,

    (SELECT COUNT(*)
     FROM gold.fact_sales) AS gold_rows;


-- 17. Compare Silver and Gold total revenue

SELECT
    (SELECT SUM(sales_amount)
     FROM silver.crm_sales) AS silver_revenue,

    (SELECT SUM(sales_amount)
     FROM gold.fact_sales) AS gold_revenue;


/*
=============================================================================
    END OF DATA QUALITY CHECKS
=============================================================================
*/
