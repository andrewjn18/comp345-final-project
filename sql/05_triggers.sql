-- 05_triggers.sql: at least two triggers for rules beyond simple constraints.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Review the capacity, assignment-overlap, valid-room, and vendor-insurance
-- requirements. Decide which rules need triggers and which use other constraints.
-- TODO T1: Business rule, target table, event, timing, and expected error message.
-- TODO T2: Business rule, target table, event, timing, and expected error message.
-- Handle UPDATE as well as INSERT where either can violate the business rule.
-- Prefer declarative CHECK/FK/UNIQUE constraints where they express the rule.
-- Use DROP TRIGGER IF EXISTS, DELIMITER blocks as needed, and restore DELIMITER ;.
-- Add success and rejection examples to 08_transactions.sql.

SELECT 'TODO: implement at least two business-rule triggers in 05_triggers.sql.' AS starter_status;
