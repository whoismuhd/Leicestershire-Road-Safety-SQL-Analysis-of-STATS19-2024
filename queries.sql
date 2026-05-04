-- Leicestershire Road Safety SQL Analysis
-- Five analytical queries against the STATS19 2024 single-year dataset.
-- Run against the roadsafety database after loading data per Part C.
--
-- Column naming note: in the 2024 release DfT renamed accident_* columns to
-- collision_* (e.g. accident_index -> collision_index, accident_severity ->
-- collision_severity, accident_reference -> collision_ref_no). The queries
-- below use the new naming.
--
-- Severity codes:
--   collision_severity / casualty_severity: 1 = Fatal, 2 = Serious, 3 = Slight
-- Casualty class codes:
--   casualty_class: 1 = Driver or rider, 2 = Passenger, 3 = Pedestrian
-- Casualty type code 1 = Pedal cycle (cyclist).

-- =========================================================================
-- QUESTION 1: Which Leicestershire district had the most reported collisions
-- in 2024 (raw counts)? Population normalisation is applied in the notebook.
-- =========================================================================

SELECT col.local_authority_ons_district AS district_code,
       COUNT(*) AS collisions
FROM lcc_collisions col
GROUP BY col.local_authority_ons_district
ORDER BY collisions DESC;

-- =========================================================================
-- QUESTION 2: Are cyclist casualties concentrated in particular districts
-- or speed-limit zones?
-- =========================================================================

SELECT col.local_authority_ons_district AS district_code,
       col.speed_limit,
       COUNT(*) AS cyclist_casualties
FROM lcc_casualties cas
JOIN lcc_collisions col USING (collision_index)
WHERE cas.casualty_type = 1
GROUP BY col.local_authority_ons_district, col.speed_limit
ORDER BY cyclist_casualties DESC;

-- =========================================================================
-- QUESTION 3: What time of day are pedestrian casualties most common
-- in Leicestershire?
-- =========================================================================

SELECT EXTRACT(HOUR FROM col.time::time) AS hour_of_day,
       COUNT(*) AS pedestrian_casualties
FROM lcc_casualties cas
JOIN lcc_collisions col USING (collision_index)
WHERE cas.casualty_class = 3
  AND col.time IS NOT NULL
GROUP BY EXTRACT(HOUR FROM col.time::time)
ORDER BY hour_of_day;

-- =========================================================================
-- QUESTION 4: Which vehicle types are most often involved in serious or
-- fatal collisions in Leicestershire?
-- =========================================================================
-- Vehicle type code lookups (most common):
--   9  = Car
--   1  = Pedal cycle
--   3  = Motorcycle (over 50cc)
--   11 = Bus or coach
--   19 = Goods vehicle (3.5 to 7.5 tonnes)
--   20 = Goods vehicle (over 7.5 tonnes)

SELECT veh.vehicle_type,
       COUNT(*) AS severe_collisions
FROM lcc_vehicles veh
JOIN lcc_collisions col USING (collision_index)
WHERE col.collision_severity IN (1, 2)
GROUP BY veh.vehicle_type
ORDER BY severe_collisions DESC;

-- =========================================================================
-- QUESTION 5: SKIPPED. Year-on-year trend would require loading the 2020
-- single-year file separately. The query template is omitted.
-- =========================================================================
