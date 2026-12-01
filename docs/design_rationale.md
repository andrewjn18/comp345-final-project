# Design Rationale - Campus Housing & Maintenance

**Status:** outline only. Develop this into the required 3-6 page document.
**Team:** TODO
**DBMS and version:** TODO

## 1. Requirements and scope

TODO: Describe the actors, events, and tasks supported by your Campus Housing &
Maintenance system. State what is outside the scope and list assumptions.

The rule labels below come from the supplied scenario brief. Your team must
define their precise meaning, examples, and enforcement.

| Rule ID | Business rule | Example | Database enforcement |
| --- | --- | --- | --- |
| BR-01 | Capacity limits | TODO | TODO |
| BR-02 | Overlapping room assignments disallowed | TODO | TODO |
| BR-03 | Work orders must reference valid rooms | TODO | TODO |
| BR-04 | Vendor insurance expiry dates | TODO | TODO |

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
| TODO | TODO | TODO | TODO |

| Relationship | Cardinality | Optionality | Bridge table, if applicable |
| --- | --- | --- | --- |
| TODO | TODO | TODO | TODO |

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
