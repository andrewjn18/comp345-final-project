-- 03_views.sql: at least three useful views.
-- Scenario: Campus Housing & Maintenance.
-- TODO: Choose housing or maintenance use cases for the view placeholders below.
-- The report topics supplied by the team are listed in ../README.md.
-- TODO V1: Reporting or security view (required).
-- TODO V2: View supporting a common application use case.
-- TODO V3: View simplifying another report or multi-table query.
-- Use explicit columns, document consumers, and prefer CREATE OR REPLACE VIEW.
-- If calling a view a security view, explain the actual permissions that enforce
-- access through that view; selecting fewer columns alone is not an access policy.

CREATE OR REPLACE VIEW HousingOccupancy AS
SELECT
  ResidenceHall.hall_name,
  Room.room_number,
  Room.capacity,
  COUNT(HousingAssignment.assignment_id) AS occupied_beds
FROM ResidenceHall
JOIN Room
  ON ResidenceHall.hall_id = Room.hall_id
LEFT JOIN HousingAssignment
  ON Room.room_id = HousingAssignment.room_id
  AND CURDATE() >= HousingAssignment.move_in_date
  AND CURDATE() < HousingAssignment.move_out_date
GROUP BY
  ResidenceHall.hall_id,
  ResidenceHall.hall_name,
  Room.room_id,
  Room.room_number,
  Room.capacity;
