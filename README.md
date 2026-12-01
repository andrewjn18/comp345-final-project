# Campus Housing & Maintenance - COMP 345 Final Project

**Status: starter scaffold.** Replace the `TODO` sections for the selected scenario
with your team's work. The SQL files currently print honest status messages;
they do not implement a database application or satisfy the final rubric yet.

## Project overview

- **Project title:** Campus Housing & Maintenance
- **Scenario:** Campus Housing & Maintenance
- **Purpose and scope:** TODO - define your team's scope using the brief below.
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

TODO: Define the precise meaning, scope, and assumptions behind these items.
The team will choose the entities, attributes, relationships, enforcement
mechanisms, query definitions, and test cases.

## Team

The assignment calls for 2-4 students.

| Team member | GitHub username | Responsibilities |
| --- | --- | --- |
| TODO | TODO | TODO |
| TODO | TODO | TODO |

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
│   └── explain.sh
└── data/
    └── README.md
```

Add the actual `docs/erd.png` after designing your model. The design rationale is
an editable Markdown outline; develop it into the required 3-6 page document and
export `docs/design_rationale.pdf` for submission. No finished ERD or report is
included in this starter. CSV files are optional when seed data uses SQL INSERTs.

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

# Run the workload and transaction demonstrations after implementing them.
mysql -h 127.0.0.1 -P 3306 -u root -p comp345_final_project < sql/07_queries.sql
mysql -h 127.0.0.1 -P 3306 -u root -p comp345_final_project < sql/08_transactions.sql

# Run the performance template after filling in sql/09_explain.sql.
./scripts/explain.sh
```

**Loading deletes and recreates the database named by `DB_NAME`**, including its
existing data. The default is `comp345_final_project`; use a dedicated project
database. Each load runs files `01_schema.sql` through `06_indexes.sql` in order.
The scripts stop on SQL errors and can be invoked from another working directory.

The starter load creates an empty database and prints a `TODO` message for each
unfinished SQL file. The workload, transaction, and performance templates also
print `TODO` messages. Successful execution currently verifies the setup only;
it is not evidence that project requirements or tests have passed.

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
- [ ] Model 8-12 core entities, at least 3 many-to-one relationships, and at
  least 2 many-to-many relationships resolved with populated bridge tables.
- [ ] Export `docs/erd.png` with keys, cardinality, participation, and assumptions.
- [ ] Document functional dependencies and reasoning to 3NF/BCNF.
- [ ] Add primary/foreign keys, NOT NULL, UNIQUE, and at least 3 business CHECKs.
- [ ] Seed at least 100 total rows, including one table with at least 50 rows.
- [ ] Implement at least 3 views, including a security or reporting view.
- [ ] Implement at least 2 stored procedures/functions and at least 2 triggers.
- [ ] Implement at least 10 workload queries covering the required SQL features.
- [ ] Compare baseline and tuned performance for 3 key queries; justify indexes.
- [ ] Implement at least 5 transaction test cases with explicit PASS/FAIL output,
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
- **Prompt 1:** "How can I make a github repository for this project?"
- **Prompt 2:** "Can you create the folder structure and starter files for this
  project so I can upload them to GitHub?"
- **Use:** Repository organization, starter SQL comments, setup scripts,
  documentation outlines, and GitHub upload guidance based on the supplied
  COMP 345 final-project instructions.
- **Follow-up prompt:** "Oh, for this project, I am doing the following, if it
  helps to make the placeholders a little more specifc, if that makes sense:"
  followed by the Campus Housing & Maintenance brief reproduced above.
- **Scope clarification:** "You're not completing anything for us, correct?"
- **Follow-up use:** Scenario-specific headings and TODO prompts only. The team
  remains responsible for all project design and implementation work.
- **Team verification:** TODO. Review generated files, implement the project,
  and verify all results before submission. Keep recording later tools/prompts.
