# Leicestershire Road Safety: SQL Analysis of STATS19 2024

A small SQL portfolio project analysing Department for Transport open road safety data, focused on the seven Leicestershire County Council district authorities.

Built as evidence for a UK local government technical placement application. The role description named SQL as a core technology and the employer (Leicestershire County Council) is responsible for the highway network across the seven LCC districts.

## What this project does

Loads the Department for Transport 2024 STATS19 road casualty dataset (412,713 rows across collisions, casualties, and vehicles) into PostgreSQL, then answers four council-relevant questions with SQL queries:

1. Which Leicestershire district had the most reported collisions in 2024, both raw and per 10,000 residents?
2. Are cyclist casualties concentrated in particular districts or speed-limit zones?
3. What time of day are pedestrian casualties most common in Leicestershire?
4. Which vehicle types are most often involved in serious or fatal collisions in Leicestershire?

Findings and charts are in `analysis.ipynb` (also exported to `analysis.html` for direct viewing).

## Findings

1. **Melton has the highest collision rate per capita** in the Leicestershire LCC area at 12.8 collisions per 10,000 residents in 2024, despite being the smallest district by population. Charnwood has the highest raw count (194 collisions) but ranks fifth on a per-capita basis.

2. **68% of cyclist casualties in Leicestershire occurred in 30 mph (urban) zones** (58 of 85 total). The largest single concentration was in Charnwood (18 cyclist casualties at 30 mph), followed by Blaby (13).

3. **Pedestrian casualties peak at school start (8am, 12 casualties) and school finish (3pm, 13 casualties)**. The two peaks together account for 25 of the 102 pedestrian casualties recorded in 2024 across the LCC area, supporting a case for school-zone road safety interventions and 20 mph zones near schools.

4. **Motorcyclists and cyclists are disproportionately represented in serious or fatal collisions**. Cars account for around 65% of vehicle involvements in severe collisions, but motorcycles (combined codes for all engine sizes) account for around 15%, despite being roughly 1% of UK vehicle traffic. Pedal cycles at around 8% are also over-represented relative to their traffic volume.

## Tech stack

| Layer | Tool |
|---|---|
| Database | PostgreSQL 16 (local, via Homebrew on macOS) |
| Loader | Python with pandas and SQLAlchemy |
| Analysis | Jupyter notebook with matplotlib |
| Data | Department for Transport STATS19 Road Safety Open Data, 2024 single-year files |

## Repository contents

| File | Purpose |
|---|---|
| `README.md` | This file |
| `99_Schema.sql` | PostgreSQL DDL reference (note: tables are auto-created from CSV columns by `load_data.py`) |
| `99_Queries.sql` | The four analytical queries with comments |
| `99_Leicestershire_LADs.md` | Reference for Leicestershire local authority district ONS codes and populations |
| `load_data.py` | Python loader that reads the CSVs and inserts into PostgreSQL |
| `analysis.ipynb` | Jupyter notebook running the four queries with chart outputs |
| `output_q1.png` to `output_q4.png` | Chart images |

The CSV data files are not committed (see `.gitignore`) because they are publicly available and large. To reproduce, see "How to run it yourself" below.

## How to run it yourself

You will need PostgreSQL 16 and Python 3.10+ installed. Tested on macOS with Homebrew Postgres.

```bash
# 1. Create the database
createdb roadsafety

# 2. Download the 2024 STATS19 data files from
#    https://www.gov.uk/government/statistical-data-sets/road-safety-open-data
#    Specifically the three "Latest full year of final validated data (2024)" CSVs:
#    - dft-road-casualty-statistics-collision-2024.csv
#    - dft-road-casualty-statistics-casualty-2024.csv
#    - dft-road-casualty-statistics-vehicle-2024.csv
#    Place them in a ./data folder
mkdir -p data
# (download the three CSVs into ./data)

# 3. Install Python dependencies
pip install psycopg2-binary pandas sqlalchemy jupyter matplotlib

# 4. Load the data (auto-creates tables from CSV columns)
python load_data.py

# 5. Create the Leicestershire-scoped views
psql -d roadsafety <<SQL
CREATE OR REPLACE VIEW lcc_collisions AS
SELECT * FROM collisions
WHERE local_authority_ons_district IN
('E07000129','E07000130','E07000131','E07000132',
 'E07000133','E07000134','E07000135');

CREATE OR REPLACE VIEW lcc_casualties AS
SELECT cas.* FROM casualties cas
JOIN lcc_collisions col USING (collision_index);

CREATE OR REPLACE VIEW lcc_vehicles AS
SELECT veh.* FROM vehicles veh
JOIN lcc_collisions col USING (collision_index);
SQL

# 6. Run the queries
psql -d roadsafety -f 99_Queries.sql

# 7. Run the notebook for charts
jupyter notebook analysis.ipynb
```

## Notes on the 2024 release

In the 2024 STATS19 release the Department for Transport renamed several columns from `accident_*` to `collision_*` (for example `accident_index` became `collision_index`, and `accident_severity` became `collision_severity`). The schema and queries in this repo use the new naming. Earlier years of STATS19 use the old naming.

## What I learned building this

A short list of things that surprised me or that I want to remember.

1. The 2024 STATS19 release renamed key columns from `accident_*` to `collision_*`. Hard-coding old column names in a schema breaks against newer data; using `if_exists="replace"` in pandas `to_sql` is a more resilient default for evolving schemas.

2. Per-capita normalisation completely reorders the district ranking. Charnwood looks worst on raw counts but is mid-table per capita; Melton looks fine on raw counts but is worst per capita. Council policy decisions framed by raw counts alone would point at the wrong intervention area.

3. The 8am and 3pm pedestrian peaks were a stronger signal than I expected, and clearly map to school timings. This is the kind of insight that an open dataset query can surface in minutes and that informs the case for 20 mph school zones.

4. Postgres views are an underused tool for analytical projects. Defining `lcc_collisions`, `lcc_casualties`, and `lcc_vehicles` once kept every downstream query short and readable.

## Why this project

I built this in preparation for the Leicestershire County Council Placement Technical Specialist application. SQL is named explicitly in the role description, and using a Leicestershire-relevant public dataset makes the relevance unmistakable. Working with UK government open data also demonstrates understanding of the data landscape councils operate in.

## Data licence

The STATS19 data used here is published by the UK Department for Transport under the Open Government Licence v3.0.

## Repo licence

MIT.

## References

- Department for Transport, Road Safety Open Data: https://www.gov.uk/government/statistical-data-sets/road-safety-open-data
- STATS19 Open Dataset Data Guide (variable definitions and code lookups): downloadable from the page above
- Office for National Statistics, Mid-Year Population Estimates: https://www.ons.gov.uk
