"""Downloads the NYC TLC trip parquet file and the zone lookup CSV."""

import os
import sys
import requests

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")

# pinning to 2023-01 — change YEAR/MONTH if you want a different file
YEAR = 2023
MONTH = 1

TRIP_URL = f"https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_{YEAR}-{MONTH:02d}.parquet"
ZONE_URL = "https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv"


def download(url: str, dest: str):
    if os.path.exists(dest):
        print(f"already have {os.path.basename(dest)}, skipping")
        return

    print(f"downloading {url}")
    # stream so we don't load big parquet entirely into memory
    with requests.get(url, stream=True, timeout=60) as r:
        r.raise_for_status()
        total = 0
        with open(dest, "wb") as f:
            for chunk in r.iter_content(chunk_size=1024 * 1024):
                f.write(chunk)
                total += len(chunk)
        print(f"  saved {total / 1024 / 1024:.1f} MB to {dest}")


def main():
    os.makedirs(DATA_DIR, exist_ok=True)

    trip_file = os.path.join(DATA_DIR, f"yellow_tripdata_{YEAR}-{MONTH:02d}.parquet")
    zone_file = os.path.join(DATA_DIR, "taxi_zone_lookup.csv")

    try:
        download(TRIP_URL, trip_file)
        download(ZONE_URL, zone_file)
    except requests.HTTPError as e:
        print(f"download failed: {e}")
        sys.exit(1)

    print("done")


if __name__ == "__main__":
    main()
