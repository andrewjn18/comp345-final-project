-- 02_seed.sql: realistic synthetic sample data.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Create housing and maintenance sample data after your schema is defined.
-- TODO: Decide what data your four scenario reports and business-rule tests need.
-- TODO: Insert >= 100 total rows, with >= 50 rows in at least one table.
-- TODO: Populate at least two bridge tables.
-- TODO: Include edge cases that exercise business rules and reporting queries.
-- Insert parent rows before child/bridge rows and use fixed, repeatable values.
-- The load script rebuilds the database first, making complete loads repeatable.
-- This file runs before views, routines, triggers, and optional tuning indexes.
-- Seed values must still satisfy all business rules; triggers are not loaded yet.
-- If using CSV, implement/document the loader; merely adding a CSV is not enough.

INSERT INTO ResidenceHall (hall_id, hall_name, location) VALUES
    (1, 'Camino Hall', 'North Paseo'),
    (2, 'Founders Hall', 'South Paseo');

INSERT INTO Room (room_id, hall_id, room_number, floor, capacity) VALUES
    (1001, 1, '101', 1, 2),
    (1002, 2, '101', 1, 1);
