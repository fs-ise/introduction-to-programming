import csv
import math
import random
from datetime import date, timedelta
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUTPUT_FILE = ROOT / "materials" / "data" / "synthetic_sales_timeseries.csv"

REGIONS = ["North", "South", "East", "West"]
PRODUCTS = ["Laptop", "Phone", "Tablet", "Monitor", "Printer"]
PRODUCT_BASES = [850, 620, 480, 390, 310]
REGION_ADJUSTMENTS = [0, 90, -45, 55]
START_DATE = date(2020, 1, 1)
NUMBER_OF_DAYS = 250
RANDOM = random.Random(112)


with OUTPUT_FILE.open("w", newline="") as csv_file:
    writer = csv.writer(csv_file)
    writer.writerow(["date", "region", "product", "turnover"])

    for day_index in range(NUMBER_OF_DAYS):
        current_date = START_DATE + timedelta(days=day_index)
        seasonal_change = 105 * math.sin(2 * math.pi * day_index / 60)

        for region_index, region in enumerate(REGIONS):
            for product_index, product in enumerate(PRODUCTS):
                trend = day_index * 0.7
                product_season = 25 * math.sin(
                    2 * math.pi * day_index / 30 + product_index
                )
                noise = RANDOM.gauss(0, 45)
                turnover = (
                    PRODUCT_BASES[product_index]
                    + REGION_ADJUSTMENTS[region_index]
                    + trend
                    + seasonal_change
                    + product_season
                    + noise
                )

                writer.writerow(
                    [
                        current_date.isoformat(),
                        region,
                        product,
                        round(max(turnover, 50), 2),
                    ]
                )

print(
    "Wrote",
    NUMBER_OF_DAYS * len(REGIONS) * len(PRODUCTS),
    "observations to",
    OUTPUT_FILE,
)
