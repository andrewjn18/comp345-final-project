-- 05_triggers.sql: at least two triggers for rules beyond simple constraints.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Review the capacity, assignment-overlap, valid-room, and vendor-insurance
-- requirements. Decide which rules need triggers and which use other constraints.
-- T1 and T2: Check nightly room capacity and student overlap on inserts and edits.
-- Handle UPDATE as well as INSERT where either can violate the business rule.
-- Prefer declarative CHECK/FK/UNIQUE constraints where they express the rule.
-- Use DROP TRIGGER IF EXISTS, DELIMITER blocks as needed, and restore DELIMITER ;.
-- Add success and rejection examples to 08_transactions.sql.

DROP TRIGGER IF EXISTS housing_assignment_no_overlap_insert;

DELIMITER //
CREATE TRIGGER housing_assignment_no_overlap_insert
BEFORE INSERT ON HousingAssignment
FOR EACH ROW
BEGIN
    DECLARE locked_student_id INT;

    SELECT student_id INTO locked_student_id
    FROM Student
    WHERE student_id = NEW.student_id
    FOR UPDATE;

    CALL check_room_capacity(NEW.room_id, NEW.move_in_date, NEW.move_out_date, NULL);

    IF EXISTS (
        SELECT 1
        FROM HousingAssignment AS a
        WHERE a.student_id = NEW.student_id
          AND a.move_in_date < NEW.move_out_date
          AND a.move_out_date > NEW.move_in_date
        FOR SHARE
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student already has an overlapping housing assignment';
    END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS housing_assignment_no_overlap_update;

DELIMITER //
CREATE TRIGGER housing_assignment_no_overlap_update
BEFORE UPDATE ON HousingAssignment
FOR EACH ROW
BEGIN
    DECLARE locked_student_id INT;

    SELECT student_id INTO locked_student_id
    FROM Student
    WHERE student_id = NEW.student_id
    FOR UPDATE;

    CALL check_room_capacity(NEW.room_id, NEW.move_in_date, NEW.move_out_date, OLD.assignment_id);

    IF EXISTS (
        SELECT 1
        FROM HousingAssignment AS a
        WHERE a.student_id = NEW.student_id
          AND a.assignment_id <> OLD.assignment_id
          AND a.move_in_date < NEW.move_out_date
          AND a.move_out_date > NEW.move_in_date
        FOR SHARE
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student already has an overlapping housing assignment';
    END IF;
END//
DELIMITER ;


-- Trigger 3: Check vendor insurance before assignment
DROP TRIGGER IF EXISTS check_vendor_insurance_insert;

DELIMITER //
CREATE TRIGGER check_vendor_insurance_insert
BEFORE INSERT ON WorkOrderVendor
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Vendor
        WHERE vendor_id = NEW.vendor_id
          AND insurance_expiry_date < NEW.assigned_date
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Vendor insurance has expired';
    END IF;
END//
DELIMITER ;


-- Trigger 4: Check vendor insurance when updating assignment
DROP TRIGGER IF EXISTS check_vendor_insurance_update;

DELIMITER //
CREATE TRIGGER check_vendor_insurance_update
BEFORE UPDATE ON WorkOrderVendor
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Vendor
        WHERE vendor_id = NEW.vendor_id
          AND insurance_expiry_date < NEW.assigned_date
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Vendor insurance has expired';
    END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS room_capacity_before_update;

DELIMITER //
CREATE TRIGGER room_capacity_before_update
BEFORE UPDATE ON Room
FOR EACH ROW
BEGIN
    DECLARE v_peak_occupancy BIGINT;

    IF NEW.capacity > 0 AND NEW.capacity < OLD.capacity THEN
        WITH arrival_dates AS (
            SELECT DISTINCT move_in_date
            FROM HousingAssignment
            WHERE room_id = OLD.room_id
            FOR SHARE
        ),
        occupancy_by_date AS (
            SELECT d.move_in_date, COUNT(*) AS occupied_beds
            FROM arrival_dates AS d
            JOIN HousingAssignment AS a
                ON a.room_id = OLD.room_id
               AND a.move_in_date <= d.move_in_date
               AND d.move_in_date < a.move_out_date
            GROUP BY d.move_in_date
            FOR SHARE OF a
        )
        SELECT COALESCE(MAX(occupied_beds), 0) INTO v_peak_occupancy
        FROM occupancy_by_date;

        IF v_peak_occupancy > NEW.capacity THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Room capacity cannot be reduced below peak occupancy';
        END IF;
    END IF;
END//
DELIMITER ;
