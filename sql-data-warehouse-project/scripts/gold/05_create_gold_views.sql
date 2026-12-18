/*
=====================================================================
 Gold Layer : Create Views (Star Schema)
=====================================================================
 gold.dim_customers   gold.dim_products   gold.fact_sales
 Surrogate keys are generated with ROW_NUMBER().
 Column names are kept the same as the Silver layer.
=====================================================================
*/
DROP VIEW IF EXISTS gold.fact_sales;
DROP VIEW IF EXISTS gold.dim_products;
DROP VIEW IF EXISTS gold.dim_customers;

-- ---------------------------------------------------------------
-- Dimension: Customers  (CRM = master, ERP enriches)
-- ---------------------------------------------------------------
CREATE VIEW gold.dim_customers AS
SELECT ROW_NUMBER() OVER (ORDER BY ci.customer_id)  AS customer_sk,
       ci.customer_id                               AS customer_id,
       ci.customer_key                              AS customer_key,
       ci.first_name                                AS first_name,
       ci.last_name                                 AS last_name,
       la.country                                   AS country,
       ci.marital_status                            AS marital_status,
       CASE WHEN ci.gender <> 'n/a' THEN ci.gender              -- CRM is master for gender
            ELSE COALESCE(ca.gender, 'n/a') END     AS gender,  -- fall back to ERP
       ca.birth_date                                AS birth_date,
       ci.created_date                              AS created_date
FROM silver.crm_customers ci
LEFT JOIN silver.erp_customer_birthdate_gender ca ON ci.customer_key = ca.customer_key
LEFT JOIN silver.erp_customer_country          la ON ci.customer_key = la.customer_key;

-- ---------------------------------------------------------------
-- Dimension: Products  (current version only: end_date IS NULL)
-- ---------------------------------------------------------------
CREATE VIEW gold.dim_products AS
SELECT ROW_NUMBER() OVER (ORDER BY pn.start_date, pn.product_key) AS product_sk,
       pn.product_id                                 AS product_id,
       pn.product_key                                AS product_key,
       pn.product_name                               AS product_name,
       pn.category_id                                AS category_id,
       COALESCE(pc.category, 'n/a')                  AS category,
       COALESCE(pc.subcategory, 'n/a')               AS subcategory,
       COALESCE(pc.maintenance_required, 'n/a')      AS maintenance_required,
       pn.cost                                       AS cost,
       pn.product_line                               AS product_line,
       pn.start_date                                 AS start_date
FROM silver.crm_products pn
LEFT JOIN silver.erp_product_categories pc ON pn.category_id = pc.category_id
WHERE pn.end_date IS NULL;                           -- drop historical versions

-- ---------------------------------------------------------------
-- Fact: Sales  (one row per order line)
-- ---------------------------------------------------------------
CREATE VIEW gold.fact_sales AS
SELECT sd.order_number  AS order_number,
       pr.product_sk    AS product_sk,
       cu.customer_sk   AS customer_sk,
       sd.order_date    AS order_date,
       sd.ship_date     AS ship_date,
       sd.due_date      AS due_date,
       sd.sales_amount  AS sales_amount,
       sd.quantity      AS quantity,
       sd.unit_price    AS unit_price
FROM silver.crm_sales sd
LEFT JOIN gold.dim_products  pr ON sd.product_key = pr.product_key
LEFT JOIN gold.dim_customers cu ON sd.customer_id = cu.customer_id;
