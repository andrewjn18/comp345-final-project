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

-- CASE 01 TODO: Successful multi-table COMMIT. Verify persisted values in later
-- queries, then clean up. Explain what this does and does not show about durability.

-- CASE 02 TODO: Multi-statement atomicity. Cause a controlled business/CHECK error,
-- roll back, and verify that none of the transaction's earlier writes remain.

-- CASE 03 TODO: FK, UNIQUE, and NOT NULL violations as separate handled subcases;
-- confirm that each rejected operation leaves the intended database state intact.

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

-- CASE 05 TODO: SAVEPOINT, ROLLBACK TO SAVEPOINT, and final transaction cleanup.

-- CASE 06 TODO: Isolation behavior using two independent, coordinated sessions.
-- A single sequential connection cannot prove concurrent visibility/isolation.
-- Add an automated helper under scripts/ when designing this test; document and
-- integrate it so the final demonstration requires no manual session switching.
