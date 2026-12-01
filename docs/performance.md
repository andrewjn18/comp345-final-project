# Campus Housing & Maintenance - Performance Evidence

**Status:** template. No measurements have been collected.

TODO: Choose three queries from your team's implemented housing and maintenance
workload. The scenario's report topics are occupancy by hall/term, average time
to close, RAs on duty schedule, and rooms with repeated issues. The query choices,
index choices, and all measurements remain for your team to supply.

## Environment and method

- MySQL server version: TODO
- Machine/OS: TODO
- Row counts per table: TODO
- Three workload queries selected from `sql/07_queries.sql`: TODO
- Baseline indexes (including automatic PK/FK indexes): TODO
- Tuning indexes: TODO
- Measurement procedure, repetitions, and cache conditions: TODO

Implement the before/after experiment in `sql/09_explain.sql` and run it with
`./scripts/explain.sh`. Keep seed data and queries fixed between comparisons.
Remove only the optional tuning indexes for the baseline, then recreate them
for the tuned run. Preserve indexes required by keys and constraints. Make the
experiment repeatable and leave the database in its documented tuned state.

Use MySQL EXPLAIN plus timing, or EXPLAIN ANALYZE for supported SELECT statements.
EXPLAIN ANALYZE actually executes its query. Save actual plans/output here; do
not report estimated cost as elapsed time or invent a speedup.

## Measurements

| Query | Purpose | Baseline time (ms) | Tuned time (ms) | Plan/rows change | Explanation |
| --- | --- | --- | --- | --- | --- |
| Q-TODO | TODO | not measured | not measured | TODO | TODO |
| Q-TODO | TODO | not measured | not measured | TODO | TODO |
| Q-TODO | TODO | not measured | not measured | TODO | TODO |

## Query plans

### First query

TODO: Include exact SQL, baseline plan/timing, tuned plan/timing, and interpretation.

### Second query

TODO: Include exact SQL, baseline plan/timing, tuned plan/timing, and interpretation.

### Third query

TODO: Include exact SQL, baseline plan/timing, tuned plan/timing, and interpretation.

## Index trade-offs

TODO: Explain column order/selectivity, extra storage, insert/update/delete
overhead, and whether each index helped at the measured data volume. A tiny
dataset may produce little or no measurable improvement; report that honestly.
