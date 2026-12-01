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

-- CASE 04 TODO: Trigger rule accepted/rejected cases with checked postconditions.

-- CASE 05 TODO: SAVEPOINT, ROLLBACK TO SAVEPOINT, and final transaction cleanup.

-- CASE 06 TODO: Isolation behavior using two independent, coordinated sessions.
-- A single sequential connection cannot prove concurrent visibility/isolation.
-- Add an automated helper under scripts/ when designing this test; document and
-- integrate it so the final demonstration requires no manual session switching.

SELECT 'TODO: transaction tests are not implemented; no PASS results are claimed.' AS starter_status;
