-- one-time setup: warehouse, database, schemas, file formats, internal stage
-- run this once before anything else

USE ROLE ACCOUNTADMIN;

CREATE WAREHOUSE IF NOT EXISTS TAXI_WH
    WITH WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE;

CREATE DATABASE IF NOT EXISTS TAXI_DB;

USE DATABASE TAXI_DB;

CREATE SCHEMA IF NOT EXISTS BRONZE;
CREATE SCHEMA IF NOT EXISTS SILVER;
CREATE SCHEMA IF NOT EXISTS GOLD;

-- file formats — one for parquet, one for csv with a header row
CREATE OR REPLACE FILE FORMAT BRONZE.parquet_format
    TYPE = PARQUET;

CREATE OR REPLACE FILE FORMAT BRONZE.csv_format
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    TRIM_SPACE = TRUE
    NULL_IF = ('', 'NULL');

-- single internal stage holds both files
CREATE OR REPLACE STAGE BRONZE.taxi_stage;
