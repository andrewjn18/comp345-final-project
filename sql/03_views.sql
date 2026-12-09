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

-- View 1: Current room occupancy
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

-- View 2: Maintenance Request Summary
CREATE OR REPLACE VIEW MaintenanceSummary AS
SELECT
  MaintenanceRequest.request_id,
  ResidenceHall.hall_name,
  Room.room_number,
  Student.first_name,
  Student.last_name,
  MaintenanceRequest.issue_description,
  MaintenanceRequest.reported_at,
  MaintenanceRequest.status
FROM MaintenanceRequest
JOIN Room
  ON MaintenanceRequest.room_id = Room.room_id
JOIN ResidenceHall
  ON Room.hall_id = ResidenceHall.hall_id
JOIN Student
  ON MaintenanceRequest.student_id = Student.student_id;

-- View 3: Vendor work order assignments
CREATE OR REPLACE VIEW VendorWorkOrders AS
SELECT
  WorkOrder.work_order_id,
  Vendor.vendor_name,
  MaintenanceRequest.issue_description,
  WorkOrderVendor.assigned_date,
  WorkOrder.status
FROM WorkOrderVendor
JOIN WorkOrder
  ON WorkOrderVendor.work_order_id = WorkOrder.work_order_id
JOIN Vendor
  ON WorkOrderVendor.vendor_id = Vendor.vendor_id
JOIN MaintenanceRequest
  ON WorkOrder.request_id = MaintenanceRequest.resquest_id;




























