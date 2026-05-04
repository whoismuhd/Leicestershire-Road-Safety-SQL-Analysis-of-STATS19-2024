import os
import pandas as pd
from sqlalchemy import create_engine

DATA_DIR = os.path.expanduser("~/Sites/roadsafety/data")
DB_URL = "postgresql+psycopg2://localhost/roadsafety"

engine = create_engine(DB_URL)

files = {
    "collision": "collisions",
    "casualty": "casualties",
    "vehicle":  "vehicles",
}

for suffix, table in files.items():
    matches = [f for f in os.listdir(DATA_DIR)
               if f.startswith(f"dft-road-casualty-statistics-{suffix}-")
               and f.endswith(".csv")]
    if not matches:
        raise FileNotFoundError(f"No CSV found for {suffix} in {DATA_DIR}")
    csv_path = os.path.join(DATA_DIR, sorted(matches)[-1])
    print(f"Loading {csv_path} into {table}...")
    df = pd.read_csv(csv_path, low_memory=False)
    df.columns = [c.lower() for c in df.columns]
    # Use replace so pandas creates the table matching the actual CSV columns
    df.to_sql(table, engine, if_exists="replace", index=False, chunksize=5000)
    count = pd.read_sql(f"SELECT COUNT(*) AS n FROM {table}", engine)["n"].iloc[0]
    print(f"  {table}: {count:,} rows loaded")

print("Done.")
