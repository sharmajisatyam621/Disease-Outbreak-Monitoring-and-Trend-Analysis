USE outbreak_db;
-- Exports CSV (no header) into ./output/<name>/ ; the dashboard reads these.

INSERT OVERWRITE LOCAL DIRECTORY '/project/output/kpi'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT disease, SUM(new_cases) AS total_cases, SUM(deaths) AS total_deaths,
       ROUND(100*SUM(deaths)/SUM(new_cases),2) AS fatality_pct
FROM outbreak_clean GROUP BY disease ORDER BY disease;

INSERT OVERWRITE LOCAL DIRECTORY '/project/output/monthly_trend'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT month_key, disease, SUM(new_cases) AS cases
FROM outbreak_clean GROUP BY month_key, disease ORDER BY month_key, disease;

INSERT OVERWRITE LOCAL DIRECTORY '/project/output/daily_ma'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT report_date, disease, cases,
       ROUND(AVG(cases) OVER (PARTITION BY disease ORDER BY report_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW),1) AS ma7
FROM (SELECT report_date, disease, SUM(new_cases) AS cases
      FROM outbreak_clean GROUP BY report_date, disease) d
ORDER BY disease, report_date;

INSERT OVERWRITE LOCAL DIRECTORY '/project/output/region_disease'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT region, disease, SUM(new_cases) AS total_cases
FROM outbreak_clean GROUP BY region, disease ORDER BY region, disease;

INSERT OVERWRITE LOCAL DIRECTORY '/project/output/hospitalization'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT region, SUM(new_cases) AS cases, SUM(hospitalized) AS hospitalized,
       ROUND(100*SUM(hospitalized)/SUM(new_cases),2) AS hosp_pct
FROM outbreak_clean GROUP BY region ORDER BY region;

INSERT OVERWRITE LOCAL DIRECTORY '/project/output/outbreak_alerts'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT o.report_date, o.region, o.disease, o.new_cases,
       ROUND((o.new_cases - s.avg_c)/s.sd_c,2) AS z_score
FROM outbreak_clean o JOIN (
  SELECT region, disease, AVG(new_cases) AS avg_c, STDDEV_POP(new_cases) AS sd_c
  FROM outbreak_clean GROUP BY region, disease) s
ON o.region=s.region AND o.disease=s.disease
WHERE o.new_cases > s.avg_c + 3*s.sd_c
ORDER BY z_score DESC;
