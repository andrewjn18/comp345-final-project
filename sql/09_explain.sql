-- 09_explain.sql: extra helper template used by scripts/explain.sh.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Select three queries from your team's implemented housing/maintenance
-- workload. Query selections, SQL, index choices, and measurements remain TODO.
-- TODO: Choose three SELECT queries from 07_queries.sql and paste the exact SQL.
-- TODO: Establish a baseline by removing only optional tuning indexes, preserving
-- indexes required by keys/constraints. Inspect current indexes before changing them.
-- TODO: Capture EXPLAIN plus timing or EXPLAIN ANALYZE for all three queries.
-- TODO: Recreate the tuning indexes from 06_indexes.sql and repeat the SAME queries.
-- TODO: Make this experiment rerunnable and leave the documented tuned indexes.
-- Keep the data fixed; do not reload/reseed between the baseline and tuned runs.
-- EXPLAIN ANALYZE executes the statement. Use read-only workload queries here.
-- Save measured results and plans in docs/performance.md.

SELECT 'TODO: BASELINE - add actual plans/timings for three selected queries.' AS starter_status;

-- Baseline query 1: TODO
-- Baseline query 2: TODO
-- Baseline query 3: TODO

SELECT 'TODO: TUNED - add the indexes, then repeat the same three queries.' AS starter_status;

-- Tuned query 1: TODO
-- Tuned query 2: TODO
-- Tuned query 3: TODO

SELECT 'No performance measurements are implemented in this starter.' AS starter_status;
