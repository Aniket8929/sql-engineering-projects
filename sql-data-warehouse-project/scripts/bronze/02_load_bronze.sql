/*=====================================================================
 Bronze Layer : Load (full load: TRUNCATE + bulk insert)
=====================================================================*/
\echo '>> Loading Bronze layer'

\echo '-- CRM'
TRUNCATE TABLE bronze.crm_customers;
\copy bronze.crm_customers FROM 'datasets/source_crm/crm_customers.csv' WITH (FORMAT csv, HEADER true)
TRUNCATE TABLE bronze.crm_products;
\copy bronze.crm_products  FROM 'datasets/source_crm/crm_products.csv'  WITH (FORMAT csv, HEADER true)
TRUNCATE TABLE bronze.crm_sales;
\copy bronze.crm_sales     FROM 'datasets/source_crm/crm_sales.csv'     WITH (FORMAT csv, HEADER true)

\echo '-- ERP'
TRUNCATE TABLE bronze.erp_customer_birthdate_gender;
\copy bronze.erp_customer_birthdate_gender FROM 'datasets/source_erp/erp_customer_birthdate_gender.csv' WITH (FORMAT csv, HEADER true)
TRUNCATE TABLE bronze.erp_customer_country;
\copy bronze.erp_customer_country          FROM 'datasets/source_erp/erp_customer_country.csv'          WITH (FORMAT csv, HEADER true)
TRUNCATE TABLE bronze.erp_product_categories;
\copy bronze.erp_product_categories        FROM 'datasets/source_erp/erp_product_categories.csv'        WITH (FORMAT csv, HEADER true)

\echo '>> Bronze load complete'
