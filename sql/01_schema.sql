-- 01_schema.sql: tables, types, keys, and constraints (MySQL 8.4).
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

SELECT 'TODO: implement schema in 01_schema.sql; no application tables exist yet.' AS starter_status;
