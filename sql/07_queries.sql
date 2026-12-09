-- 07_queries.sql: at least ten representative application/analyst queries.
-- Scenario: Campus Housing & Maintenance.
-- Report topics from the supplied brief:
--   Q01: Occupancy by hall/term.
--   Q06: Average hours to close a work order by hall.
--   Q07: RAs on duty by hall at a chosen time.
--   Q02: Rooms with repeated issues.
-- Your team defines each report and decides how the ten queries below cover
-- these topics and the required SQL features.
-- For each query, document its purpose, expected columns/result, and business use.
-- Keep these workload demonstrations repeatable; prefer read-only SELECTs here.

-- Q01: Show housing staff the total, occupied, and available beds in each hall.
-- Change the term name and date in report_day for another snapshot.
-- COUNT(a.assignment_id) gives an empty room zero occupants. Grouping by room
-- first keeps a shared room's capacity from being added once per occupant.
WITH report_day AS (
    SELECT term_id, term_name, DATE('2026-10-01') AS as_of_date
    FROM Term
    WHERE term_name = 'Fall 2026'
),
room_occupancy AS (
    SELECT d.term_name, d.as_of_date, h.hall_name, r.room_id,
           COALESCE(r.capacity, 0) AS capacity,
           COUNT(a.assignment_id) AS occupied_beds
    FROM ResidenceHall AS h
    LEFT JOIN Room AS r ON r.hall_id = h.hall_id
    CROSS JOIN report_day AS d
    LEFT JOIN HousingAssignment AS a
        ON a.room_id = r.room_id
       AND a.term_id = d.term_id
       AND a.move_in_date <= d.as_of_date
       AND a.move_out_date > d.as_of_date
    GROUP BY d.term_name, d.as_of_date, h.hall_name, r.room_id, r.capacity
)
SELECT term_name, as_of_date, hall_name,
       SUM(capacity) AS total_beds,
       SUM(occupied_beds) AS occupied_beds,
       SUM(capacity - occupied_beds) AS available_beds
FROM room_occupancy
GROUP BY term_name, as_of_date, hall_name
ORDER BY hall_name;

-- Q02: Help maintenance staff see where the same problem has recurred and when it was reported.
-- Count open and closed requests across all recorded dates.
WITH repeated_issues AS (
    SELECT room_id, issue_description, COUNT(*) AS request_count,
           MIN(reported_at) AS first_reported_at,
           MAX(reported_at) AS latest_reported_at
    FROM MaintenanceRequest
    GROUP BY room_id, issue_description
    HAVING COUNT(*) >= 2
)
SELECT i.room_id, h.hall_name, r.room_number, i.issue_description,
       i.request_count, i.first_reported_at, i.latest_reported_at
FROM repeated_issues AS i
JOIN Room AS r ON r.room_id = i.room_id
JOIN ResidenceHall AS h ON h.hall_id = r.hall_id
ORDER BY h.hall_name, r.room_number, i.issue_description;

-- Q03: Show maintenance requests from newest to oldest for each room.
-- ROW_NUMBER ranks the requests separately for each room.
SELECT h.hall_name, r.room_number, m.request_id, m.issue_description,
       m.reported_at,
       ROW_NUMBER() OVER (
           PARTITION BY m.room_id
           ORDER BY m.reported_at DESC
       ) AS request_rank
FROM MaintenanceRequest AS m
JOIN Room AS r ON r.room_id = m.room_id
JOIN ResidenceHall AS h ON h.hall_id = r.hall_id
ORDER BY h.hall_name, r.room_number, request_rank;

-- Q04 Show students who have submitted at least one maintenance request.
-- EXISTS checks whether each student hs a related maintenance request.
SELECT s.students_id, s.first_name, s.last_name, s.email
FROM Student AS s
WHERE EXISTS (
    SELECT 1
    FROM MaintenanceRequest AS m
    WHERE m.student_id = s.student_id
)
ORDER BY s.student_id;

-- Q05 Show the number of housing assignments in each residence hall.
-- The CTE counts assignments for Fall 2026
WITH hall_assignments AS (
    SELECT h.hall_name, COUNT(a.assignment_id) AS assignment_count
    FROM ResidenceHall AS h
    JOIN Room AS r ON r.hall_id = h.hall_id
    JOIN HousingAssignment AS a ON a.room_id = r.room_id
    JOIN Term AS t ON t.term_id = a.term_id
    WHERE t.term_name = 'Fall 2026'
    GROUP BY h.hall_name
)
SELECT hall_name, assignment_count
FROM hall_assignments
ORDER BY hall_name;

-- Q06: Show maintenance staff how long completed jobs took in each hall.
-- The inner query returns one duration per work order, including separate jobs for the same request.
WITH closed_work_orders AS (
    SELECT w.work_order_id, h.hall_id, h.hall_name,
           TIMESTAMPDIFF(SECOND, w.opened_at, w.closed_at) AS elapsed_seconds
    FROM WorkOrder AS w
    JOIN MaintenanceRequest AS m ON m.request_id = w.request_id
    JOIN Room AS r ON r.room_id = m.room_id
    JOIN ResidenceHall AS h ON h.hall_id = r.hall_id
    WHERE w.status = 'Closed'
)
SELECT hall_name, COUNT(work_order_id) AS closed_order_count,
       AVG(elapsed_seconds) / 3600 AS avg_hours_to_close
FROM closed_work_orders
GROUP BY hall_id, hall_name
ORDER BY hall_name;

-- Q07: Show housing staff which RA is on duty in each hall at the chosen time.
WITH report_time AS (
    SELECT TIMESTAMP('2026-10-15 20:00:00') AS as_of_time
)
SELECT h.hall_name, CONCAT_WS(' ', s.first_name, s.last_name) AS ra_name,
       d.duty_start, d.duty_end
FROM RADuty AS d
JOIN ResidentAssistant AS a ON a.student_id = d.student_id
JOIN Student AS s ON s.student_id = a.student_id
JOIN ResidenceHall AS h ON h.hall_id = d.hall_id
CROSS JOIN report_time AS t
WHERE d.duty_start <= t.as_of_time AND t.as_of_time < d.duty_end
ORDER BY h.hall_name, d.duty_start, d.duty_id;

-- Q08: Help housing staff identify students without housing assignments.
-- LEFT JOIN keeps students who have no matching assignment.
SELECT s.student_id, s.first_name, s.last_name, s.email
FROM Student AS s
LEFT JOIN HousingAssignment AS a ON a.student_id = s.student_id
WHERE a.assignment_id IS NULL
ORDER BY s.student_id;

-- Q09: Help maintenance staff find open maintenance requests.
-- Show requests reported during October 2026.
SELECT m.request_id, h.hall_name, r.room_number,
       m.issue_description, m.reported_at, m.status
FROM MaintenanceRequest AS m
JOIN Room AS r ON r.room_id = m.room_id
JOIN ResidenceHall AS h ON h.hall_id = r.hall_id
WHERE m.status = 'Open'
  AND m.reported_at >= '2026-10-01'
  AND m.reported_at < '2026-11-01'
ORDER BY m.reported_at;

-- Q10: Help maintenance staff compare work order assignments by vendor.
-- Count how many work orders each vendor has been assigned.
SELECT v.vendor_id, v.vendor_name,
       COUNT(wv.work_order_id) AS total_work_orders
FROM Vendor AS v
LEFT JOIN WorkOrderVendor AS wv ON wv.vendor_id = v.vendor_id
GROUP BY v.vendor_id, v.vendor_name
ORDER BY total_work_orders DESC, v.vendor_name;
