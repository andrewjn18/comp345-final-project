-- Q09 filters by status and then scans a reporting interval in time order.
CREATE INDEX idx_request_status_reported
    ON MaintenanceRequest (status, reported_at);

-- Q01 probes assignments by room and term. Both stay dates are in the index.
-- Its leading column also supports the room foreign key throughout this ALTER.
ALTER TABLE HousingAssignment
    DROP INDEX room_id,
    ADD INDEX idx_assignment_room_term_dates (room_id, term_id, move_in_date, move_out_date);

-- Q07 can skip shifts starting after the snapshot and check the end time.
CREATE INDEX idx_duty_start_end
    ON RADuty (duty_start, duty_end);
