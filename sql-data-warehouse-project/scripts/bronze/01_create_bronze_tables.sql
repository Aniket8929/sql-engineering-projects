/*=====================================================================
 Bronze Layer : Create Tables
=====================================================================
 No cleaning, no transformations. Column names match the source files.
=====================================================================*/
DROP TABLE IF EXISTS bronze.crm_customers;
CREATE TABLE bronze.crm_customers (
    customer_id     INT,
    customer_key    VARCHAR(50),
    first_name      VARCHAR(50),
    last_name       VARCHAR(50),
    marital_status  VARCHAR(50),
    gender          VARCHAR(50),
    created_date    DATE
);

DROP TABLE IF EXISTS bronze.crm_products;
CREATE TABLE bronze.crm_products (
    product_id    INT,
    source_key    VARCHAR(50),
    category_id   VARCHAR(50),
    product_key   VARCHAR(50),
    product_name  VARCHAR(100),
    cost          NUMERIC(12,2),
    product_line  VARCHAR(50),
    start_date    DATE,
    end_date      DATE
);

DROP TABLE IF EXISTS bronze.crm_sales;
CREATE TABLE bronze.crm_sales (
    order_number  VARCHAR(50),
    product_key   VARCHAR(50),
    customer_id   INT,
    order_date    DATE,
    ship_date     DATE,
    due_date      DATE,
    sales_amount  INT,
    quantity      INT,
    unit_price    INT
);

DROP TABLE IF EXISTS bronze.erp_customer_birthdate_gender;
CREATE TABLE bronze.erp_customer_birthdate_gender (
    customer_key  VARCHAR(50),
    birth_date    DATE,
    gender        VARCHAR(50)
);

DROP TABLE IF EXISTS bronze.erp_customer_country;
CREATE TABLE bronze.erp_customer_country (
    customer_key  VARCHAR(50),
    country       VARCHAR(50)
);

DROP TABLE IF EXISTS bronze.erp_product_categories;
CREATE TABLE bronze.erp_product_categories (
    category_id           VARCHAR(50),
    category              VARCHAR(50),
    subcategory           VARCHAR(50),
    maintenance_required  VARCHAR(50)
);
