# Disease Outbreak Monitoring & Trend Analysis (Hadoop + Hive + Docker)

## Structure
```
outbreak-project/
├── docker-compose.yml        # Hadoop (namenode, datanode) + Hive (server, metastore, postgres)
├── hadoop-hive.env           # config
├── run_all.bat               # one-click run (optional)
├── data/outbreak_data.csv    # 8,784 rows synthetic data (2024, 6 cities, 4 diseases)
├── scripts/generate_data.py  # regenerates the data
├── hive/01_create_tables.hql
├── hive/02_analysis.hql
├── hive/03_export_results.hql
├── dashboard/                # web dashboard (index.html + nginx.conf)
└── output/                   # Hive-exported CSV results (read by dashboard)
```

## Run in CMD (open CMD inside the project folder; Docker Desktop must be running)
```
docker-compose up -d
```
Wait ~90 seconds, check: `docker ps` (5 containers running). Then:
```
docker exec namenode hdfs dfs -mkdir -p /user/outbreak/raw
docker exec namenode hdfs dfs -put -f /project/data/outbreak_data.csv /user/outbreak/raw/
docker exec hive-server hive -f /project/hive/01_create_tables.hql
docker exec hive-server hive -f /project/hive/02_analysis.hql
docker exec hive-server hive -f /project/hive/03_export_results.hql
```
Or just run `run_all.bat`.

Interactive Hive: `docker exec -it hive-server hive`

HDFS web UI: http://localhost:50070

Regenerate data (optional): `docker run --rm -v "%cd%":/app -w /app python:3.11-slim python scripts/generate_data.py`

Stop: `docker-compose down`  (add `-v` to delete data)

## Web dashboard
After running the export step (step 6), open **http://localhost:8080** in your browser.
Re-run the export and refresh the page any time data changes.
(The page loads Chart.js from a CDN, so it needs internet access in the browser.)
