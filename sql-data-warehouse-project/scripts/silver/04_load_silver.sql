
/*
=============================================================================
    SILVER LAYER : LOAD (BRONZE -> SILVER)
=============================================================================

    Procedure:
        silver.load_silver()

    Execution:
        CALL silver.load_silver();

    Transformations:
        1. TRIM unwanted spaces.
        2. Standardize gender, marital status and product line
           (unknown / invalid values -> 'n/a' everywhere).
        3. Remove duplicate customers (latest record).
        4. Handle NULL and invalid values.
        5. Derive product end dates using LEAD().
        6. Derive missing order dates.
        7. Validate and calculate sales amount and unit price.
        8. Align product category IDs between CRM and ERP.
        9. Monitor execution time and handle errors.

    Load Strategy:
        FULL LOAD (TRUNCATE + INSERT)

=============================================================================
*/

CREATE OR REPLACE PROCEDURE silver.load_silver()

LANGUAGE plpgsql

AS $$

DECLARE
    t0          TIMESTAMP;
    batch_start TIMESTAMP := clock_timestamp();

BEGIN

    RAISE NOTICE '>> Starting Silver Layer Load';


    /*
    =========================================================================
        1. CRM CUSTOMERS
    =========================================================================
    */

    t0 := clock_timestamp();

    TRUNCATE TABLE silver.crm_customers;

    INSERT INTO silver.crm_customers
    (
        customer_id,
        customer_key,
        first_name,
        last_name,
        marital_status,
        gender,
        created_date
    )

    SELECT
        customer_id,
        TRIM(customer_key),
        TRIM(first_name),
        TRIM(last_name),

        -- Standardize marital status
        CASE UPPER(TRIM(marital_status))
            WHEN 'MARRIED' THEN 'Married'
            WHEN 'SINGLE'  THEN 'Single'
            ELSE 'n/a'
        END,

        -- Standardize gender
        CASE UPPER(TRIM(gender))
            WHEN 'MALE'   THEN 'Male'
            WHEN 'FEMALE' THEN 'Female'
            ELSE 'n/a'
        END,

        created_date

    FROM
    (
        SELECT
            *,
            ROW_NUMBER() OVER
            (
                PARTITION BY customer_id
                ORDER BY created_date DESC NULLS LAST
            ) AS rn

        FROM bronze.crm_customers

        WHERE customer_id IS NOT NULL

    ) AS deduplicated

    WHERE rn = 1;


    RAISE NOTICE
        'CRM Customers: % rows | Time: % seconds',
        (SELECT COUNT(*) FROM silver.crm_customers),
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - t0)::NUMERIC,
            2
        );


    /*
    =========================================================================
        2. CRM PRODUCTS
        Slowly Changing Dimension (SCD)
    =========================================================================
    */

    t0 := clock_timestamp();

    TRUNCATE TABLE silver.crm_products;

    INSERT INTO silver.crm_products
    (
        product_id,
        source_key,
        category_id,
        product_key,
        product_name,
        cost,
        product_line,
        start_date,
        end_date
    )

    SELECT
        product_id,
        TRIM(source_key),

        -- CRM uses CO_PE for pedals, ERP category list uses CO_PD
        CASE TRIM(category_id)
            WHEN 'CO_PE' THEN 'CO_PD'
            ELSE TRIM(category_id)
        END,

        TRIM(product_key),
        TRIM(product_name),

        -- Replace missing cost with zero
        COALESCE(cost, 0),

        -- Standardize product line
        CASE UPPER(TRIM(product_line))
            WHEN 'ROAD'        THEN 'Road'
            WHEN 'MOUNTAIN'    THEN 'Mountain'
            WHEN 'TOURING'     THEN 'Touring'
            WHEN 'OTHER SALES' THEN 'Other Sales'
            ELSE 'n/a'
        END,

        start_date,

        -- End date = day before the next product version
        LEAD(start_date) OVER
        (
            PARTITION BY TRIM(product_key)
            ORDER BY start_date
        ) - 1

    FROM bronze.crm_products;


    RAISE NOTICE
        'CRM Products: % rows | Time: % seconds',
        (SELECT COUNT(*) FROM silver.crm_products),
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - t0)::NUMERIC,
            2
        );


    /*
    =========================================================================
        3. CRM SALES
    =========================================================================
    */

    t0 := clock_timestamp();

    TRUNCATE TABLE silver.crm_sales;

    INSERT INTO silver.crm_sales
    (
        order_number,
        product_key,
        customer_id,
        order_date,
        ship_date,
        due_date,
        sales_amount,
        quantity,
        unit_price
    )

    WITH cleaned_data AS
    (
        SELECT
            TRIM(order_number) AS order_number,
            TRIM(product_key) AS product_key,
            customer_id,

            -- Derive missing order date
            COALESCE(order_date, ship_date - 7) AS order_date,

            ship_date,
            due_date,
            sales_amount,
            quantity,

            -- Clean invalid unit price first
            CASE
                WHEN unit_price IS NULL OR unit_price <= 0
                THEN sales_amount / NULLIF(quantity, 0)
                ELSE unit_price
            END AS clean_unit_price

        FROM bronze.crm_sales
    ),

    calculated_data AS
    (
        SELECT
            order_number,
            product_key,
            customer_id,
            order_date,
            ship_date,
            due_date,

            -- Recalculate missing, invalid or inconsistent sales
            CASE
                WHEN sales_amount IS NULL
                    OR sales_amount <= 0
                    OR sales_amount IS DISTINCT FROM
                       quantity * ABS(clean_unit_price)
                THEN quantity * ABS(clean_unit_price)

                ELSE sales_amount
            END AS clean_sales_amount,

            quantity,
            clean_unit_price

        FROM cleaned_data
    )

    SELECT
        order_number,
        product_key,
        customer_id,
        order_date,
        ship_date,
        due_date,
        clean_sales_amount,
        quantity,
        clean_unit_price

    FROM calculated_data;


    RAISE NOTICE
        'CRM Sales: % rows | Time: % seconds',
        (SELECT COUNT(*) FROM silver.crm_sales),
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - t0)::NUMERIC,
            2
        );


    /*
    =========================================================================
        4. ERP CUSTOMER BIRTHDATE & GENDER
    =========================================================================
    */

    t0 := clock_timestamp();

    TRUNCATE TABLE silver.erp_customer_birthdate_gender;

    INSERT INTO silver.erp_customer_birthdate_gender
    (
        customer_key,
        birth_date,
        gender
    )

    SELECT
        TRIM(customer_key),

        -- Remove invalid birthdates (future or before 1920)
        CASE
            WHEN birth_date > CURRENT_DATE
              OR birth_date < DATE '1920-01-01' THEN NULL
            ELSE birth_date
        END,

        -- Standardize gender
        CASE UPPER(TRIM(gender))
            WHEN 'MALE'   THEN 'Male'
            WHEN 'FEMALE' THEN 'Female'
            ELSE 'n/a'
        END

    FROM bronze.erp_customer_birthdate_gender;


    RAISE NOTICE
        'ERP Customer Birthdate Gender: % rows | Time: % seconds',
        (SELECT COUNT(*) FROM silver.erp_customer_birthdate_gender),
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - t0)::NUMERIC,
            2
        );


    /*
    =========================================================================
        5. ERP CUSTOMER COUNTRY
    =========================================================================
    */

    t0 := clock_timestamp();

    TRUNCATE TABLE silver.erp_customer_country;

    INSERT INTO silver.erp_customer_country
    (
        customer_key,
        country
    )

    SELECT
        TRIM(customer_key),

        -- Handle NULL, empty and UNKNOWN values
        CASE
            WHEN TRIM(country) IS NULL
                OR TRIM(country) = ''
                OR UPPER(TRIM(country)) = 'UNKNOWN'
            THEN 'n/a'

            ELSE TRIM(country)
        END

    FROM bronze.erp_customer_country;


    RAISE NOTICE
        'ERP Customer Country: % rows | Time: % seconds',
        (SELECT COUNT(*) FROM silver.erp_customer_country),
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - t0)::NUMERIC,
            2
        );


    /*
    =========================================================================
        6. ERP PRODUCT CATEGORIES
    =========================================================================
    */

    t0 := clock_timestamp();

    TRUNCATE TABLE silver.erp_product_categories;

    INSERT INTO silver.erp_product_categories
    (
        category_id,
        category,
        subcategory,
        maintenance_required
    )

    SELECT
        TRIM(category_id),
        TRIM(category),
        TRIM(subcategory),
        TRIM(maintenance_required)

    FROM bronze.erp_product_categories;


    RAISE NOTICE
        'ERP Product Categories: % rows | Time: % seconds',
        (SELECT COUNT(*) FROM silver.erp_product_categories),
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - t0)::NUMERIC,
            2
        );


    /*
    =========================================================================
        SILVER LAYER LOAD COMPLETED
    =========================================================================
    */

    RAISE NOTICE '==============================================';

    RAISE NOTICE
        'Silver Layer Load Completed Successfully';

    RAISE NOTICE
        'Total Execution Time: % seconds',
        ROUND(
            EXTRACT(EPOCH FROM clock_timestamp() - batch_start)::NUMERIC,
            2
        );

    RAISE NOTICE '==============================================';


EXCEPTION

    WHEN OTHERS THEN

        RAISE EXCEPTION
            'Silver Layer Load FAILED: % (SQLSTATE: %)',
            SQLERRM,
            SQLSTATE;

END;

$$;
