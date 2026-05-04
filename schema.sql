-- Leicestershire Road Safety SQL Analysis
-- Schema for STATS19 Road Safety Open Data, single year (2024)
-- Source: gov.uk/government/statistical-data-sets/road-safety-open-data
--
-- Run against the roadsafety database:
--   psql -d roadsafety -f 99_Schema.sql
--
-- All columns use TEXT or NUMERIC for compatibility across STATS19 release
-- variations. Indexes are added on the columns most used in joins and filters.

DROP TABLE IF EXISTS casualties CASCADE;
DROP TABLE IF EXISTS vehicles CASCADE;
DROP TABLE IF EXISTS collisions CASCADE;

-- =========================================================================
-- COLLISIONS: one row per reported personal-injury collision
-- =========================================================================
CREATE TABLE collisions (
    accident_index                    TEXT PRIMARY KEY,
    accident_year                     INTEGER,
    accident_reference                TEXT,
    location_easting_osgr             NUMERIC,
    location_northing_osgr            NUMERIC,
    longitude                         NUMERIC,
    latitude                          NUMERIC,
    police_force                      INTEGER,
    accident_severity                 INTEGER,
    number_of_vehicles                INTEGER,
    number_of_casualties              INTEGER,
    date                              DATE,
    day_of_week                       INTEGER,
    time                              TEXT,
    local_authority_district          INTEGER,
    local_authority_ons_district      TEXT,
    local_authority_highway           TEXT,
    first_road_class                  INTEGER,
    first_road_number                 INTEGER,
    road_type                         INTEGER,
    speed_limit                       INTEGER,
    junction_detail                   INTEGER,
    junction_control                  INTEGER,
    second_road_class                 INTEGER,
    second_road_number                INTEGER,
    pedestrian_crossing_human_control INTEGER,
    pedestrian_crossing_physical_facilities INTEGER,
    light_conditions                  INTEGER,
    weather_conditions                INTEGER,
    road_surface_conditions           INTEGER,
    special_conditions_at_site        INTEGER,
    carriageway_hazards               INTEGER,
    urban_or_rural_area               INTEGER,
    did_police_officer_attend_scene_of_accident INTEGER,
    trunk_road_flag                   INTEGER,
    lsoa_of_accident_location         TEXT
);

CREATE INDEX idx_collisions_district ON collisions(local_authority_ons_district);
CREATE INDEX idx_collisions_severity ON collisions(accident_severity);
CREATE INDEX idx_collisions_date     ON collisions(date);
CREATE INDEX idx_collisions_speed    ON collisions(speed_limit);

-- =========================================================================
-- CASUALTIES: one row per casualty (a casualty links to a collision)
-- =========================================================================
CREATE TABLE casualties (
    accident_index                  TEXT NOT NULL,
    accident_year                   INTEGER,
    accident_reference              TEXT,
    vehicle_reference               INTEGER,
    casualty_reference              INTEGER,
    casualty_class                  INTEGER,
    sex_of_casualty                 INTEGER,
    age_of_casualty                 INTEGER,
    age_band_of_casualty            INTEGER,
    casualty_severity               INTEGER,
    pedestrian_location             INTEGER,
    pedestrian_movement             INTEGER,
    car_passenger                   INTEGER,
    bus_or_coach_passenger          INTEGER,
    pedestrian_road_maintenance_worker INTEGER,
    casualty_type                   INTEGER,
    casualty_home_area_type         INTEGER,
    casualty_imd_decile             INTEGER,
    lsoa_of_casualty                TEXT
);

CREATE INDEX idx_casualties_accident_index ON casualties(accident_index);
CREATE INDEX idx_casualties_type           ON casualties(casualty_type);
CREATE INDEX idx_casualties_severity       ON casualties(casualty_severity);

-- =========================================================================
-- VEHICLES: one row per vehicle involved in a collision
-- =========================================================================
CREATE TABLE vehicles (
    accident_index                  TEXT NOT NULL,
    accident_year                   INTEGER,
    accident_reference              TEXT,
    vehicle_reference               INTEGER,
    vehicle_type                    INTEGER,
    towing_and_articulation         INTEGER,
    vehicle_manoeuvre               INTEGER,
    vehicle_direction_from          INTEGER,
    vehicle_direction_to            INTEGER,
    vehicle_location_restricted_lane INTEGER,
    junction_location               INTEGER,
    skidding_and_overturning        INTEGER,
    hit_object_in_carriageway       INTEGER,
    vehicle_leaving_carriageway     INTEGER,
    hit_object_off_carriageway      INTEGER,
    first_point_of_impact           INTEGER,
    vehicle_left_hand_drive         INTEGER,
    journey_purpose_of_driver       INTEGER,
    sex_of_driver                   INTEGER,
    age_of_driver                   INTEGER,
    age_band_of_driver              INTEGER,
    engine_capacity_cc              NUMERIC,
    propulsion_code                 INTEGER,
    age_of_vehicle                  INTEGER,
    generic_make_model              TEXT,
    driver_imd_decile               INTEGER,
    driver_home_area_type           INTEGER,
    lsoa_of_driver                  TEXT
);

CREATE INDEX idx_vehicles_accident_index ON vehicles(accident_index);
CREATE INDEX idx_vehicles_type           ON vehicles(vehicle_type);

-- =========================================================================
-- HELPER: a view that filters all three tables to Leicestershire LCC districts
-- =========================================================================
-- The seven LCC districts:
--   E07000129 Blaby
--   E07000130 Charnwood
--   E07000131 Harborough
--   E07000132 Hinckley and Bosworth
--   E07000133 Melton
--   E07000134 North West Leicestershire
--   E07000135 Oadby and Wigston
-- (Leicester city E06000016 is a unitary authority and not part of LCC.)

CREATE OR REPLACE VIEW lcc_collisions AS
SELECT *
FROM collisions
WHERE local_authority_ons_district IN
('E07000129','E07000130','E07000131','E07000132',
 'E07000133','E07000134','E07000135');

CREATE OR REPLACE VIEW lcc_casualties AS
SELECT cas.*
FROM casualties cas
JOIN lcc_collisions col USING (accident_index);

CREATE OR REPLACE VIEW lcc_vehicles AS
SELECT veh.*
FROM vehicles veh
JOIN lcc_collisions col USING (accident_index);
