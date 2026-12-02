"""Generate synthetic daily disease-outbreak data (2024) -> data/outbreak_data.csv"""
import csv, math, random, os
from datetime import date, timedelta

random.seed(42)
regions = {"Delhi": 1.3, "Mumbai": 1.5, "Kolkata": 1.1, "Chennai": 1.0, "Bengaluru": 0.9, "Hyderabad": 0.8}
# disease: (base daily cases, peak day-of-year, seasonal width, fatality rate)
diseases = {
    "Dengue":    (22, 270, 45, 0.010),
    "Malaria":   (15, 215, 40, 0.006),
    "Influenza": (40, 15,  50, 0.003),
    "Cholera":   (8,  190, 35, 0.020),
}
# injected outbreaks: (region, disease, start day-of-year, length, multiplier)
outbreaks = [("Delhi","Dengue",255,18,3.5), ("Mumbai","Malaria",200,14,3.0),
             ("Kolkata","Cholera",180,12,4.0), ("Chennai","Influenza",340,15,3.0),
             ("Hyderabad","Dengue",285,10,3.2), ("Bengaluru","Influenza",30,12,2.8)]

os.makedirs("data", exist_ok=True)
start = date(2024, 1, 1)
rows = 0
with open("data/outbreak_data.csv", "w", newline="") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["report_date","region","disease","new_cases","deaths","recovered","hospitalized"])
    for i in range(366):
        d = start + timedelta(days=i)
        doy = i + 1
        for region, rf in regions.items():
            for dis, (base, peak, width, cfr) in diseases.items():
                dist = min(abs(doy - peak), 366 - abs(doy - peak))
                season = 1 + 2.5 * math.exp(-(dist ** 2) / (2 * width ** 2))
                mult = 1.0
                for r, ds, s, ln, m in outbreaks:
                    if r == region and ds == dis and s <= doy < s + ln:
                        mult = m
                lam = base * rf * season * mult
                cases = max(0, int(random.gauss(lam, math.sqrt(lam) * 1.2)))
                deaths = sum(random.random() < cfr for _ in range(cases))
                recovered = int(cases * random.uniform(0.6, 0.9))
                hosp = int(cases * random.uniform(0.05, 0.2))
                w.writerow([d.isoformat(), region, dis, cases, deaths, recovered, hosp])
                rows += 1
print(f"Generated {rows} rows -> data/outbreak_data.csv")
