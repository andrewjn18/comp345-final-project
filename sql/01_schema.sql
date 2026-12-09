-- Active: 1794547489612@@127.0.0.1@3306@comp345_final_project
-- 01_schema.sql: tables, types, keys, and constraints (MySQL 8.4).
-- Scenario: Campus Housing & Maintenance.
-- TODO: Define the capacity, assignment-overlap, valid-room, and vendor-insurance
-- rules from the brief and decide how your database will enforce each one.
-- The load script creates/selects the database before running this file.
-- TODO: Define 8-12 core entities and the necessary bridge tables.
-- TODO: Include >= 3 many-to-one and >= 2 many-to-many relationships.
-- TODO: Add PK, FK, NOT NULL, UNIQUE, and >= 3 business CHECK constraints.
-- TODO: Specify meaningful data types and ON DELETE/UPDATE rules.
-- Create parent tables before dependent/bridge tables. Use InnoDB for transactions.
-- Keep CREATE/DROP DATABASE statements in scripts/load.sh, not this file.

-- Illustrative shape only; replace names and attributes before uncommenting:
-- CREATE TABLE entity_name (
--     entity_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
--     required_attribute VARCHAR(100) NOT NULL
-- ) ENGINE=InnoDB;

CREATE TABLE ResidenceHall (
    hall_id INT AUTO_INCREMENT PRIMARY KEY,
    hall_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(150)
);

CREATE TABLE Room (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    hall_id INT NOT NULL,
    room_number VARCHAR(10) NOT NULL,
    floor INT,
    capacity INT NOT NULL,
    UNIQUE (hall_id, room_number),
    FOREIGN KEY (hall_id) REFERENCES ResidenceHall(hall_id),
    CHECK (capacity > 0)
);

CREATE TABLE Student (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Term (
    term_id INT AUTO_INCREMENT PRIMARY KEY,
    term_name VARCHAR(50) NOT NULL UNIQUE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CHECK (end_date > start_date)
);

CREATE TABLE HousingAssignment (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    room_id INT NOT NULL,
    term_id INT NOT NULL,
    move_in_date DATE NOT NULL,
    move_out_date DATE NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (room_id) REFERENCES Room(room_id),
    FOREIGN KEY (term_id) REFERENCES Term(term_id),
    CHECK (move_out_date > move_in_date)
);

CREATE TABLE MaintenanceRequest (
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    student_id INT NOT NULL,
    issue_description VARCHAR(255) NOT NULL,
    reported_at DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (room_id) REFERENCES Room(room_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);

CREATE TABLE WorkOrder (
    work_order_id INT AUTO_INCREMENT PRIMARY KEY,
    request_id INT NOT NULL,
    opened_at DATETIME NOT NULL,
    closed_at DATETIME,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (request_id) REFERENCES MaintenanceRequest(request_id),
    CHECK (
        (status = 'Closed' AND closed_at IS NOT NULL AND closed_at >= opened_at)
        OR (status <> 'Closed' AND closed_at IS NULL)
    )
);

CREATE TABLE ResidentAssistant (
    student_id INT PRIMARY KEY,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    CHECK (end_date >= start_date)
);

CREATE TABLE RADuty (
    duty_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    hall_id INT NOT NULL,
    duty_start DATETIME NOT NULL,
    duty_end DATETIME NOT NULL,
    FOREIGN KEY (student_id) REFERENCES ResidentAssistant(student_id),
    FOREIGN KEY (hall_id) REFERENCES ResidenceHall(hall_id),
    CHECK (duty_end > duty_start)
);

CREATE TABLE Vendor (
    vendor_id INT AUTO_INCREMENT PRIMARY KEY,
    vendor_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100) NOT NULL,
    insurance_expiry_date DATE NOT NULL
);

CREATE TABLE WorkOrderVendor (
    work_order_id INT NOT NULL,
    vendor_id INT NOT NULL,
    assigned_date DATE NOT NULL,
    PRIMARY KEY (work_order_id, vendor_id),
    FOREIGN KEY (work_order_id) REFERENCES WorkOrder(work_order_id),
    FOREIGN KEY (vendor_id) REFERENCES Vendor(vendor_id)
);

CREATE TABLE Billing (
    billing_id INT AUTO_INCREMENT PRIMARY KEY,
    assignment_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    charge_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (assignment_id) REFERENCES HousingAssignment(assignment_id),
    CHECK (amount >= 0)
);
