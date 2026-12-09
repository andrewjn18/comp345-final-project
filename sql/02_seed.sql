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
    (1002, 2, '245', 1, 1),
    (1003, 1, '201', 2, 2),
    (1004, 1, '202', 2, 2),
    (1005, 1, '203', 2, 2),
    (1006, 1, '204', 2, 2),
    (1007, 1, '205', 2, 2),
    (1008, 1, '206', 2, 2),
    (1009, 1, '207', 2, 2),
    (1010, 1, '208', 2, 2),
    (1011, 1, '209', 2, 2),
    (1012, 1, '210', 2, 2),
    (1013, 2, '301', 3, 2),
    (1014, 2, '302', 3, 2),
    (1015, 2, '303', 3, 2),
    (1016, 2, '304', 3, 2),
    (1017, 2, '305', 3, 2),
    (1018, 2, '306', 3, 2),
    (1019, 2, '307', 3, 2),
    (1020, 2, '308', 3, 2),
    (1021, 2, '309', 3, 2),
    (1022, 2, '310', 3, 2);

INSERT INTO Term (term_id, term_name, start_date, end_date) VALUES
    (1, 'Fall 2026', '2026-08-30', '2026-12-19');

INSERT INTO Student (student_id, first_name, last_name, email) VALUES
    (1, 'Bubba', 'Carter', 'bubba.carter@sandiego.edu'),
    (2, 'Ralph', 'Frank', 'ralph.frank@sandiego.edu'),
    (3, 'Katniss', 'Everdeen', 'katniss.everdeen@sandiego.edu'),
    (4, 'Peeta', 'Mellark', 'peeta.mellark@sandiego.edu'),
    (5, 'Gale', 'Hawthorne', 'gale.hawthorne@sandiego.edu'),
    (6, 'Primrose', 'Everdeen', 'primrose.everdeen@sandiego.edu'),
    (7, 'Haymitch', 'Abernathy', 'haymitch.abernathy@sandiego.edu'),
    (8, 'Effie', 'Trinket', 'effie.trinket@sandiego.edu'),
    (9, 'Finnick', 'Odair', 'finnick.odair@sandiego.edu'),
    (10, 'Annie', 'Cresta', 'annie.cresta@sandiego.edu'),
    (11, 'Johanna', 'Mason', 'johanna.mason@sandiego.edu'),
    (12, 'Caesar', 'Flickerman', 'caesar.flickerman@sandiego.edu'),
    (13, 'Coriolanus', 'Snow', 'coriolanus.snow@sandiego.edu'),
    (14, 'Alma', 'Coin', 'alma.coin@sandiego.edu'),
    (15, 'Plutarch', 'Heavensbee', 'plutarch.heavensbee@sandiego.edu'),
    (16, 'Seneca', 'Crane', 'seneca.crane@sandiego.edu'),
    (17, 'Tigris', 'Snow', 'tigris.snow@sandiego.edu'),
    (18, 'Madge', 'Undersee', 'madge.undersee@sandiego.edu'),
    (19, 'Delly', 'Cartwright', 'delly.cartwright@sandiego.edu'),
    (20, 'Romulus', 'Thread', 'romulus.thread@sandiego.edu'),
    (21, 'Lucy Gray', 'Baird', 'lucygray.baird@sandiego.edu'),
    (22, 'Sejanus', 'Plinth', 'sejanus.plinth@sandiego.edu'),
    (23, 'Volumnia', 'Gaul', 'volumnia.gaul@sandiego.edu'),
    (24, 'Casca', 'Highbottom', 'casca.highbottom@sandiego.edu'),
    (25, 'Lucky', 'Flickerman', 'lucky.flickerman@sandiego.edu'),
    (26, 'Clemensia', 'Dovecote', 'clemensia.dovecote@sandiego.edu'),
    (27, 'Arachne', 'Crane', 'arachne.crane@sandiego.edu'),
    (28, 'Lysistrata', 'Vickers', 'lysistrata.vickers@sandiego.edu'),
    (29, 'Livia', 'Cardew', 'livia.cardew@sandiego.edu'),
    (30, 'Festus', 'Creed', 'festus.creed@sandiego.edu'),
    (31, 'Jessup', 'Diggs', 'jessup.diggs@sandiego.edu'),
    (32, 'Mayfair', 'Lipp', 'mayfair.lipp@sandiego.edu'),
    (33, 'Billy', 'Taupe', 'billy.taupe@sandiego.edu'),
    (34, 'Strabo', 'Plinth', 'strabo.plinth@sandiego.edu'),
    (35, 'Maysilee', 'Donner', 'maysilee.donner@sandiego.edu'),
    (36, 'Lenore Dove', 'Baird', 'lenoredove.baird@sandiego.edu'),
    (37, 'Wyatt', 'Callow', 'wyatt.callow@sandiego.edu'),
    (38, 'Louella', 'McCoy', 'louella.mccoy@sandiego.edu'),
    (39, 'Burdock', 'Everdeen', 'burdock.everdeen@sandiego.edu'),
    (40, 'Mags', 'Smith', 'mags.smith@sandiego.edu'),
    (41, 'Cinna', 'Grace', 'cinna.grace@sandiego.edu'),
    (42, 'Rue', 'Markus', 'rue.markus@sandiego.edu'),
    (43, 'Thresh', 'Johnson', 'thresh.johnson@sandiego.edu'),
    (44, 'Clove', 'Williams', 'clove.williams@sandiego.edu'),
    (45, 'Cato', 'Brown', 'cato.brown@sandiego.edu'),
    (46, 'Glimmer', 'Jones', 'glimmer.jones@sandiego.edu'),
    (47, 'Marvel', 'Miller', 'marvel.miller@sandiego.edu'),
    (48, 'Wiress', 'Davis', 'wiress.davis@sandiego.edu'),
    (49, 'Beetee', 'Latier', 'beetee.latier@sandiego.edu'),
    (50, 'Foxface', 'Wilson', 'foxface.wilson@sandiego.edu');


INSERT INTO HousingAssignment (
    assignment_id, student_id, room_id, term_id, move_in_date, move_out_date
) VALUES
    (1, 1, 1001, 1, '2026-08-30', '2026-10-01'),
    (2, 1, 1002, 1, '2026-10-01', '2026-12-19'),
    (3, 2, 1001, 1, '2026-08-30', '2026-12-19'),
    (4, 3, 1003, 1, '2026-08-30', '2026-12-19'),
    (5, 4, 1004, 1, '2026-08-30', '2026-12-19'),
    (6, 5, 1005, 1, '2026-08-30', '2026-12-19'),
    (7, 6, 1006, 1, '2026-08-30', '2026-12-19'),
    (8, 7, 1007, 1, '2026-08-30', '2026-12-19'),
    (9, 8, 1008, 1, '2026-08-30', '2026-12-19'),
    (10, 9, 1009, 1, '2026-08-30', '2026-12-19'),
    (11, 10, 1010, 1, '2026-08-30', '2026-12-19'),
    (12, 11, 1011, 1, '2026-08-30', '2026-12-19'),
    (13, 12, 1012, 1, '2026-08-30', '2026-12-19'),
    (14, 13, 1013, 1, '2026-08-30', '2026-12-19'),
    (15, 14, 1014, 1, '2026-08-30', '2026-12-19'),
    (16, 15, 1015, 1, '2026-08-30', '2026-12-19'),
    (17, 16, 1016, 1, '2026-08-30', '2026-12-19'),
    (18, 17, 1017, 1, '2026-08-30', '2026-12-19'),
    (19, 18, 1018, 1, '2026-08-30', '2026-12-19'),
    (20, 19, 1019, 1, '2026-08-30', '2026-12-19'),
    (21, 20, 1020, 1, '2026-08-30', '2026-12-19'),
    (22, 21, 1021, 1, '2026-08-30', '2026-12-19'),
    (23, 22, 1022, 1, '2026-08-30', '2026-12-19'),
    (24, 23, 1003, 1, '2026-08-30', '2026-12-19'),
    (25, 24, 1004, 1, '2026-08-30', '2026-12-19'),
    (26, 25, 1005, 1, '2026-08-30', '2026-12-19'),
    (27, 26, 1006, 1, '2026-08-30', '2026-12-19'),
    (28, 27, 1007, 1, '2026-08-30', '2026-12-19'),
    (29, 28, 1008, 1, '2026-08-30', '2026-12-19'),
    (30, 29, 1009, 1, '2026-08-30', '2026-12-19'),
    (31, 30, 1010, 1, '2026-08-30', '2026-12-19'),
    (32, 31, 1011, 1, '2026-08-30', '2026-12-19'),
    (33, 32, 1012, 1, '2026-08-30', '2026-12-19');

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
