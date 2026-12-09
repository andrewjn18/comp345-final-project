# Campus Housing & Maintenance - Performance Evidence

## Baseline indexes and predictions

`SHOW INDEX` on the MySQL 8.4 seed database returned these keys before tuning.

| Report table | Primary key | Other baseline indexes | Candidate and expected effect |
| --- | --- | --- | --- |
| Q09 · MaintenanceRequest | `request_id` | `room_id`, `student_id` | `(status, reported_at)` can find open requests in October and return them in time order. |
| Q01 · HousingAssignment | `assignment_id` | `student_id`, `room_id`, `term_id` | `(room_id, term_id, move_in_date, move_out_date)` can find a room's assignments for one term and test stay dates from the index. |
| Q07 · RADuty | `duty_id` | `student_id`, `hall_id` | `(duty_start, duty_end)` can skip future shifts and test whether a shift has already ended. |

The join tables also have primary keys. `Room` has a unique index on
`(hall_id, room_number)`, and `Term` has a unique index on `term_name`.
`ResidenceHall.hall_name` and `Student.email` are unique. A scan can still be
cheaper for the three seeded requests or shifts.

## Environment and method

MySQL 8.4.11 with InnoDB ran on macOS 27.3 (arm64), using a private Unix socket.
A single load of the project seed produced 133 rows across 12 tables.

| Table | Rows | Table | Rows |
| --- | ---: | --- | ---: |
| ResidenceHall | 2 | Room | 22 |
| Student | 50 | Term | 1 |
| HousingAssignment | 33 | Billing | 5 |
| MaintenanceRequest | 3 | WorkOrder | 3 |
| ResidentAssistant | 2 | RADuty | 3 |
| Vendor | 5 | WorkOrderVendor | 4 |

To reproduce the run, rebuild the named practice database once, then run six comparisons on that same data.

```bash
export DB_NAME=comp345_tuning_practice
bash scripts/load.sh
for run in 1 2 3 4 5 6; do
    bash scripts/explain.sh
done
```

Each comparison restores the baseline indexes, refreshes statistics with `ANALYZE TABLE`, and runs `EXPLAIN ANALYZE` on Q09, Q01, and Q07. It then installs the three tuning indexes, refreshes statistics, and calls the same procedure with the same report SQL. For Q01, one `ALTER TABLE` swaps the single-column room index and the composite index in each direction. The room foreign key has an index in both configurations. Each completed comparison leaves the tuned indexes installed. [Report SQL](../sql/07_queries.sql) · [Experiment SQL](../sql/09_explain.sql)

The first comparison warmed the buffer pool. The table summarizes the next five consecutive comparisons, with the server running throughout. Times are milliseconds to the last row at the root iterator (the second value in `actual time`, with `loops=1`). Index creation and client startup fall outside that measurement.

## Measurements

| Report | Baseline median (ms) | Tuned median (ms) | Baseline min–max (ms) | Tuned min–max (ms) | Result in both phases |
| --- | ---: | ---: | ---: | ---: | --- |
| Q09 · Open October requests | 0.0138 | 0.0107 | 0.0129–0.0143 | 0.00908–0.0125 | Requests 2 and 3, in date order |
| Q01 · October 1 occupancy | 0.0840 | 0.0675 | 0.0747–0.0882 | 0.0612–0.0837 | Camino 21 of 22 beds occupied, Founders 11 of 21 |
| Q07 · October 15 at 8 p.m. | 0.0102 | 0.00979 | 0.00925–0.0108 | 0.00821–0.0111 | Ralph Frank at Camino Hall |

### Q09 · Open requests

MySQL scanned three requests and sorted the two matches by reporting time. With `idx_request_status_reported`, the status equality and October date range selected the two matches in index order, eliminating the sort. Inserts and deletes maintain an extra index entry per request. Closing a request moves its entry to the new status.

### Q01 · Occupancy

Both plans probed assignments once per room, averaging 1.5 candidates over 22 lookups. All 33 assignments share one term, so adding the term to the lookup did little to narrow this seed. The tuned lookup covered the report because its entries contain the room, term, and stay dates along with the implicit InnoDB primary key. MySQL could check the dates and count IDs without fetching the assignment rows. The wider index uses more space per assignment and must also be updated when stay dates change.

### Q07 · RAs on duty

The baseline scanned three shifts and returned one. The tuned range included the two shifts that had started by 8 p.m. Its end-time condition excluded the outgoing RA, and the index iterator emitted one row. Both plans still sorted by hall and shift. The timing ranges overlap substantially on three shifts. The index adds storage and maintenance work when shifts are inserted, rescheduled, or deleted.

### Recorded plans

The full trees below come from the third measured comparison. MySQL reports the average rows per loop on iterators that run more than once. [Index definitions](../sql/06_indexes.sql)

<details>
<summary>Q09 baseline and tuned EXPLAIN ANALYZE</summary>

```text
Baseline
-> Nested loop inner join  (cost=1.65 rows=3) (actual time=0.0124..0.0138 rows=2 loops=1)
    -> Nested loop inner join  (cost=1.1 rows=3) (actual time=0.011..0.0118 rows=2 loops=1)
        -> Sort: m.reported_at  (cost=0.55 rows=3) (actual time=0.00875..0.00883 rows=2 loops=1)
            -> Filter: ((m.`status` = 'Open') and (m.reported_at >= TIMESTAMP'2026-10-01 00:00:00') and (m.reported_at < TIMESTAMP'2026-11-01 00:00:00'))  (cost=0.55 rows=3) (actual time=0.00396..0.00458 rows=2 loops=1)
                -> Table scan on m  (cost=0.55 rows=3) (actual time=0.00288..0.00363 rows=3 loops=1)
        -> Single-row index lookup on r using PRIMARY (room_id=m.room_id)  (cost=0.35 rows=1) (actual time=0.00123..0.00125 rows=1 loops=2)
    -> Single-row index lookup on h using PRIMARY (hall_id=r.hall_id)  (cost=0.35 rows=1) (actual time=812e-6..854e-6 rows=1 loops=2)

Tuned
-> Nested loop inner join  (cost=2.56 rows=2) (actual time=0.00879..0.0107 rows=2 loops=1)
    -> Nested loop inner join  (cost=1.86 rows=2) (actual time=0.00771..0.009 rows=2 loops=1)
        -> Index range scan on m using idx_request_status_reported over (status = 'Open' AND '2026-10-01 00:00:00' <= reported_at < '2026-11-01 00:00:00'), with index condition: ((m.`status` = 'Open') and (m.reported_at >= TIMESTAMP'2026-10-01 00:00:00') and (m.reported_at < TIMESTAMP'2026-11-01 00:00:00'))  (cost=1.16 rows=2) (actual time=0.00533..0.00592 rows=2 loops=1)
        -> Single-row index lookup on r using PRIMARY (room_id=m.room_id)  (cost=0.3 rows=1) (actual time=0.00121..0.00125 rows=1 loops=2)
    -> Single-row index lookup on h using PRIMARY (hall_id=r.hall_id)  (cost=0.3 rows=1) (actual time=666e-6..687e-6 rows=1 loops=2)
```

</details>

<details>
<summary>Q01 baseline and tuned EXPLAIN ANALYZE</summary>

```text
Baseline
-> Sort: room_occupancy.hall_name  (actual time=0.0881..0.0882 rows=2 loops=1)
    -> Table scan on <temporary>  (actual time=0.085..0.0852 rows=2 loops=1)
        -> Aggregate using temporary table  (actual time=0.0848..0.0848 rows=2 loops=1)
            -> Table scan on room_occupancy  (cost=2.5..2.5 rows=0) (actual time=0.0689..0.07 rows=22 loops=1)
                -> Materialize CTE room_occupancy  (cost=0..0 rows=0) (actual time=0.0687..0.0687 rows=22 loops=1)
                    -> Table scan on <temporary>  (actual time=0.0546..0.0557 rows=22 loops=1)
                        -> Aggregate using temporary table  (actual time=0.0544..0.0544 rows=22 loops=1)
                            -> Nested loop left join  (cost=15.3 rows=33) (actual time=0.0112..0.0379 rows=32 loops=1)
                                -> Nested loop left join  (cost=3.75 rows=22) (actual time=0.00725..0.0126 rows=22 loops=1)
                                    -> Covering index scan on h using hall_name  (cost=0.45 rows=2) (actual time=0.00192..0.00229 rows=2 loops=1)
                                    -> Index lookup on r using hall_id (hall_id=h.hall_id)  (cost=1.1 rows=11) (actual time=0.0039..0.00442 rows=11 loops=2)
                                -> Filter: ((a.term_id = '1') and (a.move_in_date <= <cache>(cast('2026-10-01' as date))) and (a.move_out_date > <cache>(cast('2026-10-01' as date))))  (cost=0.382 rows=1.5) (actual time=866e-6..0.00105 rows=1.45 loops=22)
                                    -> Index lookup on a using room_id (room_id=r.room_id)  (cost=0.382 rows=1.5) (actual time=707e-6..853e-6 rows=1.5 loops=22)

Tuned
-> Sort: room_occupancy.hall_name  (actual time=0.0675..0.0675 rows=2 loops=1)
    -> Table scan on <temporary>  (actual time=0.0642..0.0643 rows=2 loops=1)
        -> Aggregate using temporary table  (actual time=0.064..0.064 rows=2 loops=1)
            -> Table scan on room_occupancy  (cost=2.5..2.5 rows=0) (actual time=0.0499..0.051 rows=22 loops=1)
                -> Materialize CTE room_occupancy  (cost=0..0 rows=0) (actual time=0.0496..0.0496 rows=22 loops=1)
                    -> Table scan on <temporary>  (actual time=0.0413..0.0424 rows=22 loops=1)
                        -> Aggregate using temporary table  (actual time=0.041..0.041 rows=22 loops=1)
                            -> Nested loop left join  (cost=12.6 rows=33) (actual time=0.00833..0.0283 rows=32 loops=1)
                                -> Nested loop left join  (cost=3.75 rows=22) (actual time=0.00546..0.0105 rows=22 loops=1)
                                    -> Covering index scan on h using hall_name  (cost=0.45 rows=2) (actual time=0.00142..0.00171 rows=2 loops=1)
                                    -> Index lookup on r using hall_id (hall_id=h.hall_id)  (cost=1.1 rows=11) (actual time=0.00354..0.004 rows=11 loops=2)
                                -> Filter: ((a.move_in_date <= <cache>(cast('2026-10-01' as date))) and (a.move_out_date > <cache>(cast('2026-10-01' as date))))  (cost=0.257 rows=1.5) (actual time=536e-6..718e-6 rows=1.45 loops=22)
                                    -> Covering index lookup on a using idx_assignment_room_term_dates (room_id=r.room_id, term_id='1')  (cost=0.257 rows=1.5) (actual time=407e-6..536e-6 rows=1.5 loops=22)
```

</details>

<details>
<summary>Q07 baseline and tuned EXPLAIN ANALYZE</summary>

```text
Baseline
-> Sort: h.hall_name, d.duty_start, d.duty_id  (actual time=0.0103..0.0104 rows=1 loops=1)
    -> Stream results  (cost=1.4 rows=1) (actual time=0.00771..0.00842 rows=1 loops=1)
        -> Nested loop inner join  (cost=1.4 rows=1) (actual time=0.00629..0.00692 rows=1 loops=1)
            -> Nested loop inner join  (cost=1.05 rows=1) (actual time=0.00479..0.00533 rows=1 loops=1)
                -> Nested loop inner join  (cost=0.7 rows=1) (actual time=0.004..0.0045 rows=1 loops=1)
                    -> Filter: ((d.duty_start <= '2026-10-15 20:00:00') and ('2026-10-15 20:00:00' < d.duty_end))  (cost=0.35 rows=1) (actual time=0.00267..0.00308 rows=1 loops=1)
                        -> Table scan on d  (cost=0.35 rows=3) (actual time=0.00208..0.00254 rows=3 loops=1)
                    -> Single-row covering index lookup on a using PRIMARY (student_id=d.student_id)  (cost=0.35 rows=1) (actual time=0.00117..0.00121 rows=1 loops=1)
                -> Single-row index lookup on h using PRIMARY (hall_id=d.hall_id)  (cost=0.35 rows=1) (actual time=750e-6..792e-6 rows=1 loops=1)
            -> Single-row index lookup on s using PRIMARY (student_id=d.student_id)  (cost=0.35 rows=1) (actual time=0.00137..0.00137 rows=1 loops=1)

Tuned
-> Sort: h.hall_name, d.duty_start, d.duty_id  (actual time=0.00975..0.00979 rows=1 loops=1)
    -> Stream results  (cost=2.13 rows=2) (actual time=0.00796..0.00833 rows=1 loops=1)
        -> Nested loop inner join  (cost=2.13 rows=2) (actual time=0.00675..0.00704 rows=1 loops=1)
            -> Nested loop inner join  (cost=1.76 rows=2) (actual time=0.00558..0.00583 rows=1 loops=1)
                -> Nested loop inner join  (cost=1.39 rows=2) (actual time=0.00483..0.005 rows=1 loops=1)
                    -> Index range scan on d using idx_duty_start_end over (duty_start <= '2026-10-15 20:00:00'), with index condition: ((d.duty_start <= '2026-10-15 20:00:00') and ('2026-10-15 20:00:00' < d.duty_end))  (cost=1.03 rows=2) (actual time=0.00362..0.00375 rows=1 loops=1)
                    -> Single-row covering index lookup on a using PRIMARY (student_id=d.student_id)  (cost=0.4 rows=1) (actual time=0.00104..0.00108 rows=1 loops=1)
                -> Single-row index lookup on h using PRIMARY (hall_id=d.hall_id)  (cost=0.4 rows=1) (actual time=667e-6..709e-6 rows=1 loops=1)
            -> Single-row index lookup on s using PRIMARY (student_id=d.student_id)  (cost=0.4 rows=1) (actual time=0.00108..0.00113 rows=1 loops=1)
```

</details>
