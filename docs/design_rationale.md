# Design Rationale - Campus Housing & Maintenance

**Team:** Andrew Nuha and Jason Cavazos
**DBMS and version:** MySQL 8.4

## 1. Requirements and scope

The Campus Housing and Maintenance Management System is designed to help a university manage student housing and maintenance operations. The database will store information about residence halls, rooms, students, housing assignments, resident assistants (RAs), maintenance requests, work orders, vendors, and billing. The main users of this system are students, housing staff, RAs, and maintenance staff. Students will be assigned rooms and will have the ability to submit maintenance requests. Housing staff manage room assignments and occupancy. RAs will have duty schedules and maintenance staff will have tasks, repair requests, and work orders. Outside vendors may be assigned to perform work orders.

This system will support activities such as assigning students to rooms, tracking available housing, recording maintenance problems, scheduling RAs, assigning work orders to vendors, and recording housing charges.

Assumptions and Limitations:
- Each room belongs to one residence hall
- Rooms can house multiple students but cannot exceed its capacity
- A stay includes the move-in date and ends before the move-out date. A student can check out of one room and into another on the same day.
- A student can have at most one assignment on any given night, including in the same room.
- Maintenance requests are associated with a specific room
- The system records billing information but does not process actual payments

The rule labels below come from the scenario brief.

| Rule ID | Business rule | Example | Database enforcement |
| --- | --- | --- | --- |
| BR-01 | Occupied beds cannot exceed a room's capacity on any night | Founders 245 can host a September 30 arrival checking out October 1. Extending checkout to October 2 would overbook it. Camino 242 rejected a reduction from two beds to one because Bubba and Ralph shared it in September. Founders 301 accepted the same reduction because its peak was one resident. | A `CHECK` requires positive capacity. Both assignment triggers call `check_room_capacity` for each night of a proposed stay. For a positive decrease, `room_capacity_before_update` uses `FOR SHARE` to count active stays on each distinct move-in date across the room's history. It rejects a new capacity below the highest count. |
| BR-02 | One active assignment per student | The October 1 move from Camino 242 to Founders 245 works because the first assignment ends when the second begins. | Both triggers check the student's dates across all rooms and terms. An edit excludes the assignment's original ID. |
| BR-03 | Work orders must reference valid rooms | Work orders 1 and 2 both identify Camino 242 through request 1. | `WorkOrder.request_id` is a required foreign key to `MaintenanceRequest.request_id`. Each request's required `room_id` references `Room.room_id`. Storing the room on the request gives every job for that request the same room. |
| BR-04 | Vendor insurance expiry dates | A vendor cannot be assigned to a repair if their insurance expired before the assignment date. | The `check_vendor_insurance_insert` and `check_vendor_insurance_update` triggers verify that the vendor's insurance is valid on the assignment date. |

## 2. Conceptual model and ERD

![Campus Housing & Maintenance ER Diagram](erd.png)

The [MySQL Workbench EER diagram](https://github.com/andrewjn18/comp345-final-project/blob/main/docs/erd.png) shows all 12 tables, their primary and foreign keys, and the relationships between them. The cardinality and participation symbols reflect the implemented database. For example, a residence hall can have zero or many rooms, but each room must belong to one residence hall.

```mermaid
erDiagram
    ResidenceHall ||..o{ Room : contains
    Student ||..o{ HousingAssignment : receives
    Room ||..o{ HousingAssignment : hosts
    Term ||..o{ HousingAssignment : includes
```

### Core Entities, Attributes, and Identifiers

The database contains 12 tables representing campus housing and maintenance operations. The following table identifies each entity, its purpose, candidate keys, and important attributes.

| Entity | Meaning | Declared or planned candidate keys | Important attributes |
| --- | --- | --- | --- |
| ResidenceHall | Stores information about campus residence halls | hall_id, hall_name | hall_id, hall_name, location |
| Room | Stores individual rooms within residence halls | room_id, (hall_id, room_number) | room_id, hall_id, room_number, floor, capacity |
| Student | Stores information about students living on campus | student_id, email | student_id, first_name, last_name, email |
| Term | Stores university housing terms | term_id, term_name | term_id, term_name, start_date, end_date |
| HousingAssignment | Records students assigned to rooms during specific periods | assignment_id | assignment_id, student_id, room_id, term_id, move_in_date, move_out_date |
| ResidentAssistant | Identifies students who serve as RAs | student_id | student_id, start_date, end_date |
| RADuty | Records when and where RAs are scheduled to work | duty_id | duty_id, student_id, hall_id, duty_start, duty_end |
| MaintenanceRequest | Stores maintenance problems reported for rooms | request_id | request_id, room_id, student_id, issue_description, reported_at, status |
| WorkOrder | Tracks repair jobs created for maintenance requests | work_order_id | work_order_id, request_id, opened_at, closed_at, status |
| Vendor | Stores information about outside maintenance companies | vendor_id | vendor_id, vendor_name, contact_email, insurance_expiry_date |
| WorkOrderVendor | Records vendors assigned to work orders | (work_order_id, vendor_id) | work_order_id, vendor_id, assigned_date |
| Billing | Records housing charges associated with student assignments | billing_id | billing_id, assignment_id, amount, charge_date, status |

### Relationships, Cardinality, and Optionality

The following relationships show how the tables are connected, including their cardinality, optional participation, and bridge tables where applicable.

| Relationship | Cardinality | Optionality | Bridge table, if applicable |
| --- | --- | --- | --- |
| ResidenceHall -> Room | 1:N | A hall can have zero or many rooms; each room belongs to one hall | None |
| Student -> HousingAssignment | 1:N | A student can have zero or many assignments; each assignment belongs to one student | HousingAssignment |
| Room -> HousingAssignment | 1:N | A room can have zero or many assignments over time; each assignment references one room | HousingAssignment |
| Term -> HousingAssignment | 1:N | A term can have zero or many assignments; each assignment belongs to one term | None |
| Student -> ResidentAssistant | 1:0..1 | A student may or may not be an RA; each RA is one student | None |
| ResidentAssistant -> RADuty | 1:N | An RA can have zero or many scheduled duties; each duty belongs to one RA | RADuty |
| ResidenceHall -> RADuty | 1:N | A hall can have zero or many scheduled RA duties; each duty takes place at one hall | RADuty |
| Room -> MaintenanceRequest | 1:N | A room can have zero or many maintenance requests; each maintenance request references one room | None |
| Student -> MaintenanceRequest | 1:N | A student can submit zero or many requests; each request has one reporting student | None |
| MaintenanceRequest -> WorkOrder | 1:N | A request can have zero or many work orders; each work order belongs to one request | None |
| WorkOrder -> WorkOrderVendor | 1:N | A work order can have zero or many vendor assignments; each assignment references one work order | WorkOrderVendor |
| Vendor -> WorkOrderVendor | 1:N | A vendor can be assigned to zero or many work orders; each assignment references one vendor | WorkOrderVendor |
| HousingAssignment -> Billing | 1:N | A housing assignment can have zero or many charges; each charge belongs to one assignment | None |

### Many-to-Many Relationships and Bridge Tables

Student and Room: A student can live in different rooms over time, and a room can house multiple students. The HousingAssignment table connects students and rooms while storing assignment date and terms.

WorkOrder and Vendor: A work order can involve multiple vendors, and a vendor can be assigned to multiple work orders. The WorkOrderVendor table connects them.

ResidentAssistant and ResidenceHall: Resident assistants can have duties in different halls, and halls can have multiple resident assistants scheduled. The RADuty table connects them and stores duty dates and times.

## 3. Functional dependencies and normalization

The five housing tables have the functional dependencies below. Under the documented business rules, every determinant of a nontrivial dependency is a superkey.

| Relation | Determinant | Attributes it determines |
| --- | --- | --- |
| ResidenceHall | `hall_id` or `hall_name` | The other key and `location` |
| Room | `room_id` or the pair `(hall_id, room_number)` | The other key, `floor`, and `capacity` |
| Student | `student_id` or `email` | The other key, `first_name`, and `last_name` |
| Term | `term_id` or `term_name` | The other key, `start_date`, and `end_date` |
| HousingAssignment | `assignment_id` | `student_id`, `room_id`, `term_id`, `move_in_date`, and `move_out_date` |

A room number can repeat in another hall. Storing the hall name in every room would make a hall rename a multirow update. Storing it once in `ResidenceHall` lets a join on `hall_id` recover it for any room. Likewise, `HousingAssignment` records one stay and joins to the room for capacity. Its overlap rule also means a student's move-in date identifies at most one of their stays, as does their move-out date.

Functional Dependencies for the Remaining Tables

The remaining seven tables manage resident assistants, maintenance requests, work orders, vendors, and billing. Their functional dependencies are listed below.

| Relation | Determinant | Attributes it determines |
| --- | --- | --- |
| ResidentAssistant | `student_id` | `start_date`, `end_date` |
| RADuty | `duty_id` | `student_id`, `hall_id`, `duty_start`, `duty_end` |
| MaintenanceRequest | `request_id` | `room_id`, `student_id`, `issue_description`, `reported_at`, `status` |
| WorkOrder | `work_order_id` | `request_id`, `opened_at`, `closed_at`, `status` |
| Vendor | `vendor_id` | `vendor_name`, `contact_email`, `insurance_expiry_date` |
| WorkOrderVendor | `(work_order_id, vendor_id)` | `assigned_date` |
| Billing | `billing_id` | `assignment_id`, `amount`, `charge_date`, `status` |

Our database follows 3NF to avoid repeating information and keep our data consistent.

For 1NF, each table stores individual values without repeating groups. For 2NF, attributes depend on the entire key. For example, in WorkOrderVendor, the assigned_date depends on both work_order_id and vendor_id. For 3NF, we avoid storing information that depends on other non-key attributes. For example, hall names and locations are stored in ResidenceHall instead of being repeated in Room.

This also helps avoid data anomalies. If a vendor changes their email, we only update it once (update anomaly). We can add a residence hall without having any rooms yet (insertion anomaly), and removing a vendor from a work order doesn't delete the vendor's information (deletion anomaly).

Overall, separating the tables helps prevent duplicate information while keeping everything connected through primary and foreign keys.

## 4. Mapping to the relational schema

### Relational Mapping and Database Constraints

The following table shows how the conceptual model was mapped into relational tables, including primary keys, foreign keys, and other constraints.

| Table | Primary key | Foreign keys | Other constraints |
| --- | --- | --- | --- |
| ResidenceHall | `hall_id` | None | `hall_name` UNIQUE and NOT NULL |
| Room | `room_id` | `hall_id` -> ResidenceHall | `hall_id`, `room_number`, and `capacity` NOT NULL; UNIQUE (`hall_id`, `room_number`); CHECK (`capacity > 0`) |
| Student | `student_id` | None | `email` UNIQUE and NOT NULL |
| Term | `term_id` | None | `term_name`, `start_date`, and `end_date` NOT NULL; `term_name` UNIQUE; CHECK (`end_date > start_date`) |
| HousingAssignment | `assignment_id` | `student_id` -> Student, `room_id` -> Room, `term_id` -> Term | Foreign keys and dates NOT NULL; CHECK (`move_out_date > move_in_date`) |
| MaintenanceRequest | `request_id` | `room_id` -> Room, `student_id` -> Student | Foreign keys, `issue_description`, `reported_at`, and `status` NOT NULL |
| WorkOrder | `work_order_id` | `request_id` -> MaintenanceRequest | `request_id`, `opened_at`, and `status` NOT NULL; CHECK ensures closed orders have a valid closing date |
| ResidentAssistant | `student_id` | `student_id` -> Student | `start_date` and `end_date` NOT NULL; CHECK (`end_date >= start_date`) |
| RADuty | `duty_id` | `student_id` -> ResidentAssistant, `hall_id` -> ResidenceHall | Foreign keys and duty times NOT NULL; CHECK (`duty_end > duty_start`) |
| Vendor | `vendor_id` | None | `vendor_name`, `contact_email`, and `insurance_expiry_date` NOT NULL |
| WorkOrderVendor | (`work_order_id`, `vendor_id`) | `work_order_id` -> WorkOrder, `vendor_id` -> Vendor | Composite primary key; `assigned_date` NOT NULL |
| Billing | `billing_id` | `assignment_id` -> HousingAssignment | `assignment_id`, `amount`, `charge_date`, and `status` NOT NULL; CHECK (`amount >= 0`) |

We used INT for IDs, VARCHAR for names and descriptions, DATE and DATETIME for dates and schedules, and DECIMAL(10,2) for billing amounts. We used NOT NULL for required information and UNIQUE to prevent duplicate values. Foreign keys connect our tables and prevent records from referencing information that doesn't exist. Since we did not specify ON DELETE or ON UPDATE actions, MySQL uses restrictive behavior to protect referenced records. We also used CHECK constraints for rules like positive room capacity and valid dates. More complicated rules, such as overlapping housing assignments and vendor insurance expiration, require triggers.

## 5. Implementation, workload, and performance

The seed inserts 133 rows across 12 tables. It loads students, halls, and rooms before the assignments and shifts that reference them. The 33 housing assignments cover 32 students because Bubba Carter has two successive stays. The `HousingOccupancy` view reports occupancy for the current date. Q01 uses a fixed term and date so the demo can be repeated.

Q01 counts assignments active on a chosen date in a chosen term. It uses a left join to keep empty rooms in the result. Counting assignment IDs gives those rooms zero occupants. Grouping by room before summing by hall counts each room's capacity once. On October 1, 2026, Camino Hall had 21 of 22 beds occupied and one available. Founders Hall had 11 of 21 occupied and ten available.

Q02 defines a repeated issue as two or more requests with the same issue description in the same room. It counts open and closed requests across all recorded dates. Each result shows the hall and room, the request count, and the first and latest report times. For Camino Hall 242 (room ID 1001), the closed October 5 laundry report and the open October 19 report count as two requests for the same problem.

Q06 measures the average time from opening to closing a work order in each hall. It averages the elapsed seconds for closed orders, then converts the result to hours. In the seed run, Camino Hall had two closed orders for request 1. Each counted once because each was a separate job with its own opening and closing times. The jobs took 90 and 180 minutes, giving an average of 135 minutes (2.25 hours). Founders Hall's only order was still open, so the hall had no completed job to report.

Q07 lists the hall, RA name, and shift start and end times for each RA on duty at the chosen time. A shift includes its start time and excludes its end time. On October 15, 2026, Camino Hall returned exactly one row at each check. Bubba Carter (student 1) was on duty at 7:59 p.m., and Ralph Frank (student 2) took over at 8:00 p.m. At 8:00 p.m. the following evening, the report showed Bubba Carter at Founders Hall.

Across five measured MySQL runs, Q09's median fell from 0.0138 to 0.0107 ms. The status and reporting-time index returned the two open October requests in date order and removed a sort. Q01's median fell from 0.0840 to 0.0675 ms. Its wider room index covered the term, dates, and assignment ID used in each of 22 lookups. Q07 used the shift-time index to skip a future shift, but its baseline and tuned timing ranges overlapped on three shifts (medians of 0.0102 and 0.00979 ms). The request and shift indexes add entries to maintain on writes. The covering index uses more space per assignment and must be maintained when a student's dates change. [Measured plans and index trade-offs](performance.md)

## 6. Integrity, reliability, and limitations

Both assignment triggers use `FOR UPDATE` to lock the student and then the room. The room lock serializes bookings for the same room, and the nightly `FOR SHARE` read sees a booking that committed while it waited. In Case 04, the test reads the error message because both capacity and overlap violations use SQLSTATE `45000`. It verifies zero rows for the test student before rollback, when it can still detect a mistakenly accepted insert.

### Transaction Testing

We tested six transaction cases covering COMMIT, ROLLBACK, constraint violations, room capacity, SAVEPOINT, and transaction isolation. Cases 01-05 are included in `sql/08_transactions.sql`, while Case 06 uses `scripts/test_isolation` to demonstrate REPEATABLE READ with two MySQL connections. All six tests passed, and temporary test data was removed.

### Limitations and Reproducibility

The database was successfully rebuilt and tested using MySQL. All 10 queries and three views executed successfully. The system records billing information but does not process payments. Since the sample database contains only 133 rows, performance results may differ with larger datasets.
