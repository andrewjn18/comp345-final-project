-- 04_functions.sql: at least two stored procedures/functions for business logic.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Choose which housing or maintenance operations belong in stored logic.
-- Your team defines their behavior, parameters, validation, and implementation.
-- R1: Check that one bed is available on every night of a proposed assignment.
-- R2: Close a work order and validate its completion date.
-- Use DROP PROCEDURE/FUNCTION IF EXISTS before creation when rerunning alone.
-- Use DELIMITER around compound bodies and restore DELIMITER ; at the end.
-- Keep transaction ownership clear between a procedure and its caller.
-- Choose SQL SECURITY and routine privileges deliberately for your use case.

-- Pass NULL for a new assignment or the existing assignment ID for an edit.
-- The caller's transaction holds the room lock until commit or rollback.
DROP PROCEDURE IF EXISTS check_room_capacity;

DELIMITER //
CREATE PROCEDURE check_room_capacity (
    IN p_room_id INT,
    IN p_move_in_date DATE,
    IN p_move_out_date DATE,
    IN p_ignore_assignment_id INT
)
READS SQL DATA
SQL SECURITY INVOKER
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_occupied_beds BIGINT;
    DECLARE v_night DATE;

    IF p_move_in_date IS NULL OR p_move_out_date IS NULL OR p_move_out_date <= p_move_in_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A stay requires a move-out date after its move-in date';
    END IF;

    SELECT r.capacity INTO v_capacity
    FROM Room AS r
    WHERE r.room_id = p_room_id
    FOR UPDATE;

    IF v_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room does not exist';
    END IF;

    SET v_night = p_move_in_date;
    WHILE v_night < p_move_out_date DO
        SELECT COUNT(*) INTO v_occupied_beds
        FROM HousingAssignment AS a
        WHERE a.room_id = p_room_id
          AND a.move_in_date <= v_night
          AND a.move_out_date > v_night
          AND (p_ignore_assignment_id IS NULL OR a.assignment_id <> p_ignore_assignment_id)
        FOR SHARE;

        IF v_occupied_beds >= v_capacity THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is at capacity for the requested dates';
        END IF;

        SET v_night = v_night + INTERVAL 1 DAY;
    END WHILE;
END//
DELIMITER ;

-- Procedure 2: Close a completed work order
DROP PROCEDURE IF EXISTS close_work_order;

DELIMITER //

CREATE PROCEDURE close_work_order (
    IN p_work_order_id INT,
    IN p_closed_at DATETIME
)
BEGIN
    DECLARE v_opened_at DATETIME;

    SELECT opened_at INTO v_opened_at
    FROM WorkOrder
    WHERE work_order_id = p_work_order_id;

    IF v_opened_at IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Work order does not exist';
    END IF;

    IF p_closed_at IS NULL OR p_closed_at < v_opened_at THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid closing date';
    END IF;

    UPDATE WorkOrder
    SET status = 'Closed',
        closed_at = p_closed_at
    WHERE work_order_id = p_work_order_id;
END//

DELIMITER ;
