-- Run after the project load. Both phases use the same rows and report SQL.
DROP PROCEDURE IF EXISTS explain_report_plans;
DROP PROCEDURE IF EXISTS restore_baseline_indexes;

DELIMITER //
CREATE PROCEDURE explain_report_plans()
BEGIN
    SELECT 'Q09' AS report;
    EXPLAIN ANALYZE
    SELECT m.request_id, h.hall_name, r.room_number,
           m.issue_description, m.reported_at, m.status
    FROM MaintenanceRequest AS m
    JOIN Room AS r ON r.room_id = m.room_id
    JOIN ResidenceHall AS h ON h.hall_id = r.hall_id
    WHERE m.status = 'Open'
      AND m.reported_at >= '2026-10-01'
      AND m.reported_at < '2026-11-01'
    ORDER BY m.reported_at;

    SELECT 'Q01' AS report;
    EXPLAIN ANALYZE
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

    SELECT 'Q07' AS report;
    EXPLAIN ANALYZE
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
END//

CREATE PROCEDURE restore_baseline_indexes()
BEGIN
    -- The optional index can already be absent after an interrupted run.
    IF EXISTS (SELECT 1 FROM information_schema.statistics
               WHERE table_schema = DATABASE() AND table_name = 'MaintenanceRequest'
                 AND index_name = 'idx_request_status_reported') THEN
        DROP INDEX idx_request_status_reported ON MaintenanceRequest;
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.statistics
               WHERE table_schema = DATABASE() AND table_name = 'HousingAssignment'
                 AND index_name = 'idx_assignment_room_term_dates') THEN
        -- Restore the original foreign-key index in the same ALTER.
        ALTER TABLE HousingAssignment
            DROP INDEX idx_assignment_room_term_dates,
            ADD INDEX room_id (room_id);
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.statistics
               WHERE table_schema = DATABASE() AND table_name = 'RADuty'
                 AND index_name = 'idx_duty_start_end') THEN
        DROP INDEX idx_duty_start_end ON RADuty;
    END IF;
END//
DELIMITER ;

CALL restore_baseline_indexes();
ANALYZE TABLE MaintenanceRequest, HousingAssignment, RADuty;
SELECT 'Baseline' AS index_configuration;
CALL explain_report_plans();

CREATE INDEX idx_request_status_reported
    ON MaintenanceRequest (status, reported_at);
ALTER TABLE HousingAssignment
    DROP INDEX room_id,
    ADD INDEX idx_assignment_room_term_dates (room_id, term_id, move_in_date, move_out_date);
CREATE INDEX idx_duty_start_end
    ON RADuty (duty_start, duty_end);
ANALYZE TABLE MaintenanceRequest, HousingAssignment, RADuty;
SELECT 'Tuned' AS index_configuration;
CALL explain_report_plans();

DROP PROCEDURE restore_baseline_indexes;
DROP PROCEDURE explain_report_plans;
