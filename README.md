# Campus Housing & Maintenance - COMP 345 Final Project

## Project overview

- **Project title:** Campus Housing & Maintenance
- **Scenario:** Campus Housing & Maintenance
- **Purpose and scope:** This database manages campus residence halls, rooms, students, housing assignments, resident assistants, maintenance requests, work orders, vendors, and billing. It tracks housing occupancy, prevents overlapping assignments, enforces room capacity limits, and checks vendor insurance dates. It also provides reports on occupancy, maintenance activity, RA schedules, and repeated maintenance issues.
- **DBMS:** MySQL 8.4 for this starter
- **Database name:** `comp345_final_project`

The assignment also accepts PostgreSQL. If your team chooses it, adapt the SQL,
client commands, and scripts together before implementation.

## Scenario brief supplied by the team

Manage residence halls, rooms, students, assignments, RAs, maintenance requests,
work orders, vendors, and billing.

Business rules to define and implement:

- Capacity limits.
- Overlapping room assignments disallowed.
- Work orders must reference valid rooms.
- Vendor insurance expiry dates.

Report topics to develop:

- Occupancy by hall/term.
- Average time to close.
- RAs on duty schedule.
- Rooms with repeated issues.

The database uses stored procedures and triggers to check room capacity,
prevent overlapping housing assignments, and verify vendor insurance dates.
Foreign keys ensure that work orders reference valid rooms. The reporting
queries cover occupancy, maintenance completion times, RA duty schedules,
and repeated maintenance issues.

## Team

| Team member | Responsibilities |
| --- | --- |
| Jason Cavazos | SQL views, workload queries, transaction tests, and database testing |
| Andrew Nuha | Database design, stored procedures, triggers, indexes, performance testing, and documentation |

## Repository layout

```text
.
├── README.md
├── .gitignore
├── .gitattributes
├── docs/
│   ├── README.md
│   ├── design_rationale.md
│   └── performance.md
├── sql/
│   ├── 01_schema.sql
│   ├── 02_seed.sql
│   ├── 03_views.sql
│   ├── 04_functions.sql
│   ├── 05_triggers.sql
│   ├── 06_indexes.sql
│   ├── 07_queries.sql
│   ├── 08_transactions.sql
│   └── 09_explain.sql
├── scripts/
│   ├── common.sh
│   ├── load.sh
│   ├── explain.sh
│   └── test_isolation
└── data/
    └── README.md
```

The current ERD export and the cardinalities for the implemented tables are in
[the design rationale](docs/design_rationale.md). The final deliverable includes
a 3–6 page PDF. The current seed data uses SQL INSERTs.

## Setup and run

Prerequisites: a running local MySQL 8.4 server, the `mysql` command-line client,
and Bash (macOS/Linux, or WSL on Windows). The scripts do not install or start
MySQL. Use a local development account allowed to create/drop the project
database and create its tables, views, routines, and triggers.

Run these commands from this repository's root directory:

```bash
# Needed if your download or GitHub browser upload did not preserve permissions.
chmod +x scripts/load.sh scripts/explain.sh

# Inspect the generated SQL without connecting to a database.
./scripts/load.sh --dry-run

# Rebuild the local project database. Enter your MySQL password when prompted.
./scripts/load.sh

# Run the workload and transaction demonstrations.
mysql -h 127.0.0.1 -P 3306 -u root -p comp345_final_project < sql/07_queries.sql
mysql -h 127.0.0.1 -P 3306 -u root -p comp345_final_project < sql/08_transactions.sql

# Run Case 06 using two independent MySQL connections.
python3 scripts/test_isolation

# Compare baseline and tuned plans for Q09, Q01, and Q07 on the loaded database.
./scripts/explain.sh
```

**Loading deletes and recreates the database named by `DB_NAME`**, including its
existing data. The default is `comp345_final_project`; use a dedicated project
database. Each load runs files `01_schema.sql` through `06_indexes.sql` in order.
The scripts stop on SQL errors and can be invoked from another working directory.

### Rehearsal results

The seed contains 133 rows, including 50 students, 22 rooms, and 33 housing assignments.
Q01 returns these Fall 2026 totals for October 1.

| Hall | Total beds | Occupied | Available |
| --- | ---: | ---: | ---: |
| Camino Hall | 22 | 21 | 1 |
| Founders Hall | 21 | 11 | 10 |

Q04 returns the two students who reported maintenance issues, Bubba Carter (1) and Ralph Frank (2).
Q07 shows Bubba at Camino at 7:59 p.m. on October 15 and Ralph at 8:00 p.m.
Q09 returns open requests 2 and 3 in reporting-date order. Transaction Case 04 checks that Founders 245 rejects a stay extending into its booked night and that the rejected assignment was never saved.

In the measured runs, Q09 eliminated a sort and Q01 used a covering index for its 22 room lookups. Q07 used the shift-time index, with overlapping baseline and tuned timings on three shifts. [Measurements and execution plans](docs/performance.md)

### Connection settings

The scripts use these environment variables; they do not read a `.env` file:

| Variable | Default | Purpose |
| --- | --- | --- |
| `DB_NAME` | `comp345_final_project` | Project database to create or query |
| `DB_HOST` | `127.0.0.1` | Local MySQL host |
| `DB_PORT` | `3306` | MySQL port |
| `DB_USER` | `root` | MySQL account |
| `MYSQL_BIN` | `mysql` | MySQL client command or full executable path |
| `MYSQL_LOGIN_PATH` | unset | Optional saved MySQL login profile |

For example, `DB_USER=student ./scripts/load.sh` uses the `student` account.
Change the explicit `mysql` commands above to match any custom settings.
Passwords are requested interactively rather than stored in the repository.

For a saved local connection, configure a profile once:

```bash
mysql_config_editor set --login-path=comp345 --host=127.0.0.1 --port=3306 --user=root --password
MYSQL_LOGIN_PATH=comp345 ./scripts/load.sh
MYSQL_LOGIN_PATH=comp345 ./scripts/explain.sh
mysql --login-path=comp345 comp345_final_project < sql/07_queries.sql
mysql --login-path=comp345 comp345_final_project < sql/08_transactions.sql
```

When `MYSQL_LOGIN_PATH` is set, that profile supplies the host, port, user, and
password; `DB_HOST`, `DB_PORT`, and `DB_USER` are ignored by the scripts.
See the official [MySQL connection documentation](https://dev.mysql.com/doc/refman/8.4/en/connection-options.html)
and [login-path options](https://dev.mysql.com/doc/refman/8.4/en/option-file-options.html).

## Implementation checklist

- [ ] Document actors, scope, and business rules for Campus Housing & Maintenance.
- [x] Model 8-12 core entities, at least 3 many-to-one relationships, and at
  least 2 many-to-many relationships resolved with populated bridge tables.
- [ ] Export `docs/erd.png` with keys, cardinality, participation, and assumptions.
- [ ] Document functional dependencies and reasoning to 3NF/BCNF.
- [x] Add primary/foreign keys, NOT NULL, UNIQUE, and at least 3 business CHECKs.
- [x] Seed at least 100 total rows, including one table with at least 50 rows.
- [x] Implement at least 3 views, including a security or reporting view.
- [x] Implement at least 2 stored procedures/functions and at least 2 triggers.
- [x] Implement at least 10 workload queries covering the required SQL features.
- [x] Compare baseline and tuned performance for three key queries and justify the indexes.
- [x] Implement at least 5 transaction test cases with explicit PASS/FAIL output,
  expected-error handling, cleanup, and meaningful ACID/isolation demonstrations.
- [ ] Verify setup and demonstrations can be rerun without leftover test data.
- [ ] Finish the 3-6 page rationale and document exact commands/expected outputs.
- [ ] Update the Assistance section with additional AI tools and prompts used.

## Upload to GitHub

Create one private repository for the team. Upload the contents of this folder
using **Add file > Upload files**, then commit the changes. Upload the extracted
files and folders, not the ZIP archive. `README.md`, `docs`, `sql`, `scripts`, and
`data` should appear at the repository's top level.

Include `.gitignore` and `.gitattributes`; Finder shows hidden files with
Command-Shift-period. If you already created a README on GitHub, replace it with
this one. Add teammates through **Settings > Collaborators**. Provide the grader
access if submitting a private repository link.

The repository stores your source files; run the database locally with MySQL.

## Assistance

- **Tool:** OpenAI Codex.
- **Prompt 1:** "How can I make a GitHub repository for this project?"
- **Prompt 2:** "Can you create the folder structure and starter files for this
  project, so I can upload them to GitHub?"
- **Use:** Repository organization, starter SQL comments, setup scripts,
  documentation outlines, and GitHub upload guidance based on the supplied
  COMP 345 final-project instructions.
- **Follow-up prompt:** "For this project, I am doing the following, if it
  helps to make the placeholders a little more specific:"
  followed by the Campus Housing & Maintenance brief reproduced above.
- **Scope clarification:** "Please ensure you are not completing anything on our behalf."
- **Follow-up use:** Scenario-specific headings and TODO prompts only. The team
  remains responsible for all project design and implementation work.
- For the later rehearsal and tuning request, Codex corrected the Q04 student ID, implemented the Q09, Q01, and Q07 index comparisons, and measured their execution plans on the project seed.
- **Team verification:** The team tested the database using MySQL, successfully loaded the schema and sample data, verified all 10 workload queries and 3 views, tested the stored procedures, and confirmed all 6 transaction test cases passed. Performance testing and execution plans are documented in docs/performance.md.

- **Tool:** OpenAI ChatGPT.

Use: Assisted with drafting and reviewing beginner-level SQL queries, stored procedures, transaction tests, and database documentation. Helped test COMMIT, ROLLBACK, SAVEPOINT, and transaction isolation, verify query and view results, troubleshoot MySQL errors, and review project requirements.
