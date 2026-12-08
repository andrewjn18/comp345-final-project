-- Active: 1794547489612@@127.0.0.1@3306@comp345_final_project
-- 01_schema.sql: tables, types, keys, and constraints (MySQL 8.4).
-- Scenario: Campus Housing & Maintenance.
-- TODO: Define the capacity, assignment-overlap, valid-room, and vendor-insurance
-- rules from the brief and decide how your database will enforce each one.
-- The load script creates/selects the database before running this file.
-- TODO: Define 8-12 core entities and the necessary bridge tables.
-- TODO: Include >= 3 many-to-one and >= 2 many-to-many relationships.
-- TODO: Add PK, FK, NOT NULL, UNIQUE, and >= 3 business CHECK constraints.
-- TODO: Specify meaningful data types and ON DELETE/UPDATE rules.
-- Create parent tables before dependent/bridge tables. Use InnoDB for transactions.
-- Keep CREATE/DROP DATABASE statements in scripts/load.sh, not this file.

-- Illustrative shape only; replace names and attributes before uncommenting:
-- CREATE TABLE entity_name (
--     entity_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
--     required_attribute VARCHAR(100) NOT NULL
-- ) ENGINE=InnoDB;

CREATE TABLE ResidenceHall (
    hall_id INT AUTO_INCREMENT PRIMARY KEY,
    hall_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(150)
);

CREATE TABLE Room (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    hall_id INT NOT NULL,
    room_number VARCHAR(10) NOT NULL,
    floor INT,
    capacity INT NOT NULL,
    UNIQUE (hall_id, room_number),
    FOREIGN KEY (hall_id) REFERENCES ResidenceHall(hall_id),
    CHECK (capacity > 0)
);
