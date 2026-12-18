/*
=====================================================================
 Init : Create Database and Schemas   (PostgreSQL)
=====================================================================
=====================================================================
*/
DROP DATABASE IF EXISTS datawarehouse;
CREATE DATABASE datawarehouse;
\connect datawarehouse

CREATE SCHEMA bronze;   -- raw data, loaded as-is from source files
CREATE SCHEMA silver;   -- cleaned, standardised, deduplicated
CREATE SCHEMA gold;     -- business-ready star schema (views)
