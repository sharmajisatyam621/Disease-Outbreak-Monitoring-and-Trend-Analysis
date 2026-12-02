-- Step 1: raw external table on top of HDFS data
CREATE DATABASE IF NOT EXISTS outbreak_db;
USE outbreak_db;

DROP TABLE IF EXISTS outbreak_raw;
CREATE EXTERNAL TABLE outbreak_raw (
  report_date STRING,
  region      STRING,
  disease     STRING,
  new_cases   INT,
  deaths      INT,
  recovered   INT,
  hospitalized INT
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/outbreak/raw'
TBLPROPERTIES ("skip.header.line.count"="1");

-- Step 2: cleaned table with proper date + month columns
DROP TABLE IF EXISTS outbreak_clean;
CREATE TABLE outbreak_clean STORED AS ORC AS
SELECT
  CAST(report_date AS DATE)                 AS report_date,
  date_format(report_date, 'yyyy-MM')       AS month_key,
  region, disease, new_cases, deaths, recovered, hospitalized
FROM outbreak_raw
WHERE new_cases IS NOT NULL AND new_cases >= 0;

SELECT COUNT(*) AS total_rows FROM outbreak_clean;
SELECT * FROM outbreak_clean LIMIT 5;
