-- 06_indexes.sql: optional workload-driven tuning indexes.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Choose index candidates after writing your housing/maintenance schema
-- and workload queries. Column selections and index definitions remain TODO.
-- TODO: For each index, name the query/use case, columns/order, and expected gain.
-- TODO: Explain selectivity, storage cost, and insert/update/delete overhead.
-- Primary/unique keys and foreign keys may already supply indexes; inspect those
-- before adding duplicates. Keep required key/constraint indexes in the schema.
-- The load script rebuilds the database before this file, so normal CREATE INDEX
-- statements can be used here without accumulating indexes between full loads.
-- Use MySQL-compatible syntax; do not copy PostgreSQL partial-index syntax.
-- Compare three queries before/after tuning in 09_explain.sql and docs/performance.md.

SELECT 'TODO: add justified tuning indexes in 06_indexes.sql.' AS starter_status;
