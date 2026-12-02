USE outbreak_db;
SET hive.cli.print.header=true;

-- Q1: Total cases, deaths and case fatality rate by disease
SELECT disease, SUM(new_cases) AS total_cases, SUM(deaths) AS total_deaths,
       ROUND(100*SUM(deaths)/SUM(new_cases),2) AS fatality_pct
FROM outbreak_clean GROUP BY disease ORDER BY total_cases DESC;

-- Q2: Top 3 hotspot regions for each disease
SELECT disease, region, total_cases, rnk FROM (
  SELECT disease, region, SUM(new_cases) AS total_cases,
         RANK() OVER (PARTITION BY disease ORDER BY SUM(new_cases) DESC) AS rnk
  FROM outbreak_clean GROUP BY disease, region
) t WHERE rnk <= 3 ORDER BY disease, rnk;

-- Q3: Monthly trend per disease
SELECT month_key, disease, SUM(new_cases) AS cases
FROM outbreak_clean GROUP BY month_key, disease ORDER BY disease, month_key;

-- Q4: Month-over-month growth % (Dengue)
SELECT month_key, cases, prev_cases,
       ROUND(100*(cases-prev_cases)/prev_cases,1) AS mom_growth_pct
FROM (
  SELECT month_key, SUM(new_cases) AS cases,
         LAG(SUM(new_cases)) OVER (ORDER BY month_key) AS prev_cases
  FROM outbreak_clean WHERE disease='Dengue' GROUP BY month_key
) t ORDER BY month_key;

-- Q5: 7-day moving average (Dengue, Delhi) for Sep-Oct
SELECT report_date, new_cases,
       ROUND(AVG(new_cases) OVER (ORDER BY report_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW),1) AS ma_7day
FROM outbreak_clean
WHERE disease='Dengue' AND region='Delhi'
  AND report_date BETWEEN '2024-09-01' AND '2024-10-15'
ORDER BY report_date;

-- Q6: Outbreak detection - days > mean + 3 std-dev for that region/disease
WITH stats AS (
  SELECT region, disease, AVG(new_cases) AS avg_c, STDDEV_POP(new_cases) AS sd_c
  FROM outbreak_clean GROUP BY region, disease
)
SELECT o.report_date, o.region, o.disease, o.new_cases,
       ROUND(s.avg_c,1) AS avg_cases,
       ROUND((o.new_cases - s.avg_c)/s.sd_c,2) AS z_score
FROM outbreak_clean o JOIN stats s ON o.region=s.region AND o.disease=s.disease
WHERE o.new_cases > s.avg_c + 3*s.sd_c
ORDER BY z_score DESC LIMIT 20;

-- Q7: Peak month for each disease
SELECT disease, month_key, cases FROM (
  SELECT disease, month_key, SUM(new_cases) AS cases,
         RANK() OVER (PARTITION BY disease ORDER BY SUM(new_cases) DESC) AS rnk
  FROM outbreak_clean GROUP BY disease, month_key
) t WHERE rnk = 1;

-- Q8: Hospitalization rate by region
SELECT region, SUM(new_cases) AS cases, SUM(hospitalized) AS hospitalized,
       ROUND(100*SUM(hospitalized)/SUM(new_cases),2) AS hosp_pct
FROM outbreak_clean GROUP BY region ORDER BY hosp_pct DESC;
