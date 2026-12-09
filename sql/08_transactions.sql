-- 08_transactions.sql: transaction, integrity, and reliability demonstrations.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Adapt the test placeholders to your team's housing and maintenance rules,
-- including capacity, assignment overlap, valid rooms, and vendor insurance.
-- Define the exact inputs and expected outcomes yourselves before writing tests.
-- TODO: Implement >= 5 representative cases with explicit PASS/FAIL output.
-- Document expected and actual outcomes for each case. A heading is not a test.
-- Catch expected violations inside stored test routines/handlers so mysql can
-- finish the file without --force. Distinguish the expected SQLSTATE/error from
-- unexpected errors; an arbitrary exception must not count as a passed test.
-- Assert postconditions and remove test data with ROLLBACK or deliberate cleanup.
-- Keep CREATE/DROP test-routine DDL outside test transactions (implicit commits).

-- CASE 01: Successful multi-table COMMIT.
-- Add a student and maintenance request, verify both, then clean up.
START TRANSACTION;

INSERT INTO Student (first_name, last_name, email)
VALUES ('Commit', 'Test', CONCAT('commit-', UUID(), '@example.invalid'));

SET @case01_student_id = LAST_INSERT_ID();

INSERT INTO MaintenanceRequest (room_id, student_id, issue_description, reported_at, status)
VALUES (1001, @case01_student_id, 'Test maintenance request', '2026-10-24 12:00:00', 'Open');

SET @case01_request_id = LAST_INSERT_ID();

COMMIT;

SELECT COUNT(*) INTO @case01_saved_rows
FROM MaintenanceRequest
WHERE request_id = @case01_request_id
  AND student_id = @case01_student_id;

START TRANSACTION;

DELETE FROM MaintenanceRequest
WHERE request_id = @case01_request_id;

DELETE FROM Student
WHERE student_id = @case01_student_id;

COMMIT;

SELECT 'Successful multi-table COMMIT' AS test_case,
       CASE WHEN @case01_saved_rows = 1
                 AND NOT EXISTS (
                     SELECT 1 FROM Student
                     WHERE student_id = @case01_student_id
                 )
            THEN 'PASS' ELSE 'FAIL' END AS result;

-- CASE 02: Multi-statement atomicity and ROLLBACK.
-- Add a student, cause a CHECK error, and verify the student was not saved.
DROP PROCEDURE IF EXISTS test_atomicity_rollback;

DELIMITER //
CREATE PROCEDURE test_atomicity_rollback()
BEGIN
    DECLARE v_student_id INT;
    DECLARE v_message TEXT;
    DECLARE v_error_number INT;
    DECLARE v_saved_rows BIGINT;
    DECLARE v_original_capacity INT;
    DECLARE v_final_capacity INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'Multi-statement atomicity' AS test_case, 'FAIL' AS result,
               v_message AS observed_message;
    END;

    SELECT capacity INTO v_original_capacity
    FROM Room
    WHERE room_id = 1001;

    START TRANSACTION;

    INSERT INTO Student (first_name, last_name, email)
    VALUES ('Rollback', 'Test', CONCAT('rollback-', UUID(), '@example.invalid'));
    SET v_student_id = LAST_INSERT_ID();

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            GET STACKED DIAGNOSTICS CONDITION 1
                v_error_number = MYSQL_ERRNO, v_message = MESSAGE_TEXT;

        UPDATE Room
        SET capacity = 0
        WHERE room_id = 1001;
    END;

    ROLLBACK;

    SELECT COUNT(*) INTO v_saved_rows
    FROM Student
    WHERE student_id = v_student_id;

    SELECT capacity INTO v_final_capacity
    FROM Room
    WHERE room_id = 1001;

    SELECT 'Multi-statement atomicity' AS test_case,
           CASE WHEN v_error_number = 3819
                     AND v_saved_rows = 0
                     AND v_final_capacity = v_original_capacity
                THEN 'PASS' ELSE 'FAIL' END AS result,
           v_message AS observed_message, v_saved_rows AS remaining_students;
END//
DELIMITER ;

CALL test_atomicity_rollback();
DROP PROCEDURE test_atomicity_rollback;

-- CASE 03: Test FK, UNIQUE, and NOT NULL constraints.
-- Each invalid insert should fail without saving any data.
DROP PROCEDURE IF EXISTS test_constraint_rejections;

DELIMITER //
CREATE PROCEDURE test_constraint_rejections()
BEGIN
    DECLARE v_fk_error INT DEFAULT 0;
    DECLARE v_unique_error INT DEFAULT 0;
    DECLARE v_null_error INT DEFAULT 0;
    DECLARE v_existing_email VARCHAR(100);
    DECLARE v_students_before BIGINT;
    DECLARE v_students_after BIGINT;
    DECLARE v_requests_before BIGINT;
    DECLARE v_requests_after BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Constraint tests' AS test_case, 'FAIL' AS result,
               'Unexpected SQL error' AS observed_message;
    END;

    SELECT email INTO v_existing_email
    FROM Student
    WHERE student_id = 1;

    SELECT COUNT(*) INTO v_students_before FROM Student;
    SELECT COUNT(*) INTO v_requests_before FROM MaintenanceRequest;

    START TRANSACTION;

    -- Test foreign key constraint.
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            GET STACKED DIAGNOSTICS CONDITION 1 v_fk_error = MYSQL_ERRNO;

        INSERT INTO MaintenanceRequest
            (room_id, student_id, issue_description, reported_at, status)
        VALUES (-1, 1, 'Test request', '2026-10-25 12:00:00', 'Open');
    END;

    -- Test UNIQUE constraint.
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            GET STACKED DIAGNOSTICS CONDITION 1 v_unique_error = MYSQL_ERRNO;

        INSERT INTO Student (first_name, last_name, email)
        VALUES ('Duplicate', 'Test', v_existing_email);
    END;

    -- Test NOT NULL constraint.
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            GET STACKED DIAGNOSTICS CONDITION 1 v_null_error = MYSQL_ERRNO;

        INSERT INTO Student (first_name, last_name, email)
        VALUES ('Missing', 'Email', NULL);
    END;

    ROLLBACK;

    SELECT COUNT(*) INTO v_students_after FROM Student;
    SELECT COUNT(*) INTO v_requests_after FROM MaintenanceRequest;

    SELECT 'Foreign key violation' AS test_case,
           CASE WHEN v_fk_error = 1452 THEN 'PASS' ELSE 'FAIL' END AS result,
           v_fk_error AS observed_error
    UNION ALL
    SELECT 'UNIQUE violation',
           CASE WHEN v_unique_error = 1062 THEN 'PASS' ELSE 'FAIL' END,
           v_unique_error
    UNION ALL
    SELECT 'NOT NULL violation',
           CASE WHEN v_null_error = 1048 THEN 'PASS' ELSE 'FAIL' END,
           v_null_error
    UNION ALL
    SELECT 'No changes saved',
           CASE WHEN v_students_before = v_students_after
                     AND v_requests_before = v_requests_after
                THEN 'PASS' ELSE 'FAIL' END,
           NULL;
END//
DELIMITER ;

CALL test_constraint_rejections();
DROP PROCEDURE test_constraint_rejections;

-- CASE 04: Room 1002 is free on September 30 and full on October 1.
-- A two-night insert must raise the capacity error and leave zero rows for the test student.
-- After rollback, Q01 in 07_queries.sql shows one occupied bed in each hall on October 1.
DROP PROCEDURE IF EXISTS test_capacity_on_second_night;

DELIMITER //
CREATE PROCEDURE test_capacity_on_second_night()
BEGIN
    DECLARE v_student_id INT;
    DECLARE v_message TEXT;
    DECLARE v_saved_rows BIGINT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'Room capacity on the second night' AS test_case, 'FAIL' AS result,
               v_message AS observed_message, v_saved_rows AS rows_before_rollback;
    END;

    START TRANSACTION;
    CALL check_room_capacity(1002, '2026-09-30', '2026-10-01', NULL);

    INSERT INTO Student (first_name, last_name, email)
    VALUES ('Capacity', 'Test', CONCAT('capacity-', UUID(), '@example.invalid'));
    SET v_student_id = LAST_INSERT_ID();

    BEGIN
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
        INSERT INTO HousingAssignment (student_id, room_id, term_id, move_in_date, move_out_date)
        VALUES (v_student_id, 1002, 1, '2026-09-30', '2026-10-02');
    END;

    SELECT COUNT(*) INTO v_saved_rows
    FROM HousingAssignment
    WHERE student_id = v_student_id;
    ROLLBACK;

    SELECT 'Room capacity on the second night' AS test_case,
           CASE WHEN v_message = 'Room is at capacity for the requested dates' AND v_saved_rows = 0
                THEN 'PASS' ELSE 'FAIL' END AS result,
           v_message AS observed_message, v_saved_rows AS rows_before_rollback;
END//
DELIMITER ;

CALL test_capacity_on_second_night();
DROP PROCEDURE test_capacity_on_second_night;

-- CASE 05: Test SAVEPOINT and partial ROLLBACK.
-- Undo the second student update, then roll back the entire transaction.
DROP PROCEDURE IF EXISTS test_savepoint_rollback;

DELIMITER //
CREATE PROCEDURE test_savepoint_rollback()
BEGIN
    DECLARE v_original_first_name VARCHAR(50);
    DECLARE v_original_last_name VARCHAR(50);
    DECLARE v_partial_first_name VARCHAR(50);
    DECLARE v_partial_last_name VARCHAR(50);
    DECLARE v_final_first_name VARCHAR(50);
    DECLARE v_final_last_name VARCHAR(50);
    DECLARE v_message TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'SAVEPOINT test' AS test_case, 'FAIL' AS result,
               v_message AS observed_message;
    END;

    SELECT first_name, last_name
    INTO v_original_first_name, v_original_last_name
    FROM Student
    WHERE student_id = 1;

    START TRANSACTION;

    UPDATE Student
    SET first_name = 'SavepointTest'
    WHERE student_id = 1;

    SAVEPOINT after_first_update;

    UPDATE Student
    SET last_name = 'Temporary'
    WHERE student_id = 1;

    ROLLBACK TO SAVEPOINT after_first_update;

    SELECT first_name, last_name
    INTO v_partial_first_name, v_partial_last_name
    FROM Student
    WHERE student_id = 1;

    ROLLBACK;

    SELECT first_name, last_name
    INTO v_final_first_name, v_final_last_name
    FROM Student
    WHERE student_id = 1;

    SELECT 'SAVEPOINT test' AS test_case,
           CASE WHEN v_partial_first_name = 'SavepointTest'
                     AND v_partial_last_name = v_original_last_name
                     AND v_final_first_name = v_original_first_name
                     AND v_final_last_name = v_original_last_name
                THEN 'PASS' ELSE 'FAIL' END AS result;
END//
DELIMITER ;

CALL test_savepoint_rollback();
DROP PROCEDURE test_savepoint_rollback;

-- CASE 06 TODO: Isolation behavior using two independent, coordinated sessions.
-- A single sequential connection cannot prove concurrent visibility/isolation.
-- Add an automated helper under scripts/ when designing this test; document and
-- integrate it so the final demonstration requires no manual session switching.
