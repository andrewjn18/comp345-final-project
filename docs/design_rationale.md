# Design Rationale - Campus Housing & Maintenance

**Status:** outline only. Develop this into the required 3-6 page document.
**Team:** Andrew Nuha and Jason Cavazos
**DBMS and version:** TODO

## 1. Requirements and scope

The Campus Housing and Maintenance Management System is designed to help a university manage student housing and maintenance operations. The database will store information about residence halls, rooms, students, housing assignments, resident assistants (RAs), maintenance requests, work orders, vendors, and billing. The main users of this system are students, housing staff, RAs, and maintenance staff. Students will be assigned rooms and will have the ability to submit maintenance requests. Housing staff manage room assignments and occupancy. RAs will have duty schedules and maintenance staff will have tasks, repair requests, and work orders. Outside vendors may be assigned to perform work orders.

This system will support activities such as assigning students to rooms, tracking available housing, recording maintenance problems, scheduling RAs, assigning work orders to vendors, and recording housing charges.

Assumptions and Limitations:
- Each room belongs to one residence hall
- Rooms can house multiple students but cannot exceed its capacity
- Students cannot be assigned two different rooms across overlapping dates
- Maintenance requests are associated with a specific room
- The system records billing information but does not process actual payments

The rule labels below come from the supplied scenario brief. Your team must
define their precise meaning, examples, and enforcement.

| Rule ID | Business rule | Example | Database enforcement |
| --- | --- | --- | --- |
| BR-01 | Capacity limits | A room with a capacity of 2 cannot have 3 students assigned during the same period | CHECK constraint for positive capacity; trigger for occupancy limits |
| BR-02 | Overlapping room assignments disallowed | A student cannot be assigned to Room 101 and Room 205 during overlapping dates | Trigger checks assignment dates before inserting or updating |
| BR-03 | Work orders must reference valid rooms | A maintenance work order cannot be created for a room that does not exist | Foreign keys connect WorkOrder to MaintenanceRequest and MaintenanceRequest to Room |
| BR-04 | Vendor insurance expiry dates | A vendor cannot be assigned to a repair if their insurance expired before the assignment date | Trigger checks vendor insurance expiration when assigning work. |

## 2. Conceptual model and ERD

TODO: Add the exported ERD as `erd.png` and link or embed it here after it exists.

TODO: Decide how your model represents the halls, rooms, students, assignments,
RAs, maintenance requests, work orders, vendors, and billing in the brief.

Explain the 8-12 core entities, their attributes, and the chosen identifiers.
Document at least 3 many-to-one and 2 many-to-many relationships, including
cardinality, optionality, and the bridge tables that resolve M:N relationships.
Discuss weak entities if the model uses them.

| Entity | Meaning | Candidate keys | Important attributes |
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

Many to Many Relationships:
Student and Room: A student can live in different rooms over time, and a room can house multiple students. The HousingAssignment table connects students and rooms while storing assignment date and terms.

WorkOrder and Vendor: A work order can involve multiple vendors, and a vendor can be assigned to multiple work orders. The WorkOrderVendor table connects them.

ResidentAssistant and ResidenceHall: Resident assistants can have duties in different halls, and halls can have multiple resident assistants scheduled. The RADuty table connects them and stores duty dates and times.

## 3. Functional dependencies and normalization

For each relation, identify candidate keys and functional dependencies. Explain
the steps to 3NF or BCNF, the insertion/update/deletion anomalies avoided, and
why each decomposition preserves the intended data. Justify any deliberate
denormalization.

| Relation | Functional dependencies | Normal form | Reasoning |
| --- | --- | --- | --- |
| TODO | TODO | TODO | TODO |

## 4. Mapping to the relational schema

Map ERD entities and relationships to tables, columns, keys, data types, and
constraints. Explain nullability, uniqueness, CHECK rules, and ON DELETE/UPDATE
choices. Explain which rules require stored logic instead of simple constraints.

| Table | Primary key | Foreign keys | Other constraints |
| --- | --- | --- | --- |
| TODO | TODO | TODO | TODO |

## 5. Implementation, workload, and performance

Describe the data-generation approach, row counts, referential loading order,
views, procedures/functions, triggers, and representative workload queries.
Explain the purpose of the security or reporting view.

TODO: Define the scenario's reports: occupancy by hall/term, average time to
close, RAs on duty schedule, and rooms with repeated issues. State your team's
definitions and expected outputs before documenting the implemented SQL.

Summarize three baseline/tuned query comparisons from `performance.md`. Justify
each index by access pattern and selectivity; discuss storage and write costs.

## 6. Integrity, reliability, and limitations

Explain expected-error handling, COMMIT/ROLLBACK behavior, savepoints, and the
transaction cases in `../sql/08_transactions.sql`. Describe how isolation is
demonstrated with independent sessions and how test data is cleaned up.

Document limitations and confirm the README's setup and run commands work on a
clean machine. Record observed results instead of treating TODO output as a pass.
