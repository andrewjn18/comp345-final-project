-- 02_seed.sql: realistic synthetic sample data.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Create housing and maintenance sample data after your schema is defined.
-- TODO: Decide what data your four scenario reports and business-rule tests need.
-- TODO: Insert >= 100 total rows, with >= 50 rows in at least one table.
-- TODO: Populate at least two bridge tables.
-- TODO: Include edge cases that exercise business rules and reporting queries.
-- Insert parent rows before child/bridge rows and use fixed, repeatable values.
-- The load script rebuilds the database first, making complete loads repeatable.
-- This file runs before views, routines, triggers, and optional tuning indexes.
-- Seed values must still satisfy all business rules; triggers are not loaded yet.
-- If using CSV, implement/document the loader; merely adding a CSV is not enough.

INSERT INTO ResidenceHall (hall_id, hall_name, location) VALUES
    (1, 'Camino Hall', 'North Paseo'),
    (2, 'Founders Hall', 'South Paseo');

INSERT INTO Room (room_id, hall_id, room_number, floor, capacity) VALUES
    (1001, 1, '242', 1, 2),
    (1002, 2, '245', 1, 1);

INSERT INTO Term (term_id, term_name, start_date, end_date) VALUES
    (1, 'Fall 2026', '2026-08-30', '2026-12-19');

INSERT INTO Student (student_id, first_name, last_name, email) VALUES
    (1, 'Bubba', 'C.', 'bubbac@sandiego.edu'),
    (2, 'Ralph', 'F.', 'ralphf@sandiego.edu');

INSERT INTO HousingAssignment (
    assignment_id, student_id, room_id, term_id, move_in_date, move_out_date
) VALUES
    (1, 1, 1001, 1, '2026-08-30', '2026-10-01'),
    (2, 1, 1002, 1, '2026-10-01', '2026-12-19'),
    (3, 2, 1001, 1, '2026-08-30', '2026-12-19');

INSERT INTO MaintenanceRequest (
    request_id, room_id, student_id, issue_description, reported_at, status
) VALUES
    (1, 1001, 2, 'Laundry machine stops before the spin cycle.', '2026-10-05 08:15:00', 'Closed'),
    (2, 1001, 2, 'Laundry machine stops before the spin cycle.', '2026-10-19 17:40:00', 'Open'),
    (3, 1002, 1, 'Ant infestation around the window.', '2026-10-21 19:30:00', 'Open');

INSERT INTO WorkOrder (work_order_id, request_id, opened_at, closed_at, status) VALUES
    (1, 1, '2026-10-05 09:00:00', '2026-10-05 10:30:00', 'Closed'),
    (2, 1, '2026-10-05 13:00:00', '2026-10-05 16:00:00', 'Closed'),
    (3, 3, '2026-10-22 08:00:00', NULL, 'Open');

INSERT INTO ResidentAssistant (student_id, start_date, end_date) VALUES
    (1, '2026-08-30', '2026-12-19'),
    (2, '2026-08-30', '2026-12-19');

INSERT INTO RADuty (duty_id, student_id, hall_id, duty_start, duty_end) VALUES
    (1, 1, 1, '2026-10-15 16:00:00', '2026-10-15 20:00:00'),
    (2, 2, 1, '2026-10-15 20:00:00', '2026-10-16 00:00:00'),
    (3, 1, 2, '2026-10-16 18:00:00', '2026-10-16 22:00:00');

INSERT INTO Vendor (vendor_id, vendor_name, contact_email, insurance_expiry_date) VALUES
    (1, 'Campus Plumbing Services', 'contact@campusplumbing.example', '2027-12-31'),
    (2, 'Reliable Electrical', 'info@reliableelectrical.example', '2027-06-30'),
    (3, 'Green Cleaning Services', 'office@greencleaning.example', '2027-09-15'),
    (4, 'West Coast HVAC', 'service@westcoasthvac.example', '2027-11-30'),
    (5, 'Campus Pest Control', 'help@campuspestcontrol.example', '2027-08-31');

INSERT INTO WorkOrderVendor (work_order_id, vendor_id, assigned_date) VALUES
    (1, 1, '2026-10-05'),
    (2, 2, '2026-10-05'),
    (3, 5, '2026-10-22'),
    (3, 3, '2026-10-22');

INSERT INTO Billing (billing_id, assignment_id, amount, charge_date, status) VALUES
    (1, 1, 2500.00, '2026-08-30', 'Paid'),
    (2, 1, 150.00, '2026-09-15', 'Paid'),
    (3, 2, 2500.00, '2026-10-01', 'Pending'),
    (4, 3, 2500.00, '2026-08-30', 'Paid'),
    (5, 3, 75.00, '2026-10-10', 'Pending');
