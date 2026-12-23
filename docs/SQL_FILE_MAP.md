# SQL File Map — Student Feedback and Faculty Performance Analysis System

During the source-map inspection, no SQL was run and no database/privilege was changed. A later isolated MySQL run is documented under `evidence/sql_run_demo/`; the original `feedback_demo` schema remains unchanged. Paths below are relative to the repository root. Line numbers refer to the current checked-in files.

## Summary of authoritative sources

- Runtime MySQL DDL and stored objects: `backend/db/schema.sql`; seeded DML: `backend/db/seed.sql`; retrieval queries: `backend/db/queries.sql`; cursor and demonstration calls: `backend/db/programs.sql`; transactions: `backend/db/transactions.sql`; privileges: `backend/db/privileges.sql`.
- `scripts/setup-db.ps1` runs the root schema and seed scripts. It is a reset/setup command, not a safe read-only evidence command.
- MySQL files under `SQL_Implementation/MySQL/`, `Student_Feedback_RDBMS_Report/SQL_Implementation/MySQL/`, and `RDBMS_Lab_Report_Output/SQL_Implementation/MySQL/` duplicate the root schema, seed, queries, programs, and transaction files byte-for-byte. Their privilege scripts are not identical; use root `backend/db/privileges.sql` only after reviewing the account/password and on a disposable database.
- `backend/db/oracle/` is a separate Oracle SQL/PLSQL implementation. Project documentation says it has not been executed. It is not the website database.
- Report SQL excerpts are not necessarily executable project code. In particular, `TEMP-REPORT-001` course CRUD appears in `RDBMS_Lab_Report_Output/report-source.md`, not in the canonical SQL implementation.

## 1. Section 6 — DDL and DML

| Report Requirement | Exact File Path | SQL Object or Statement | Line Range | Evidence Available | Status |
|---|---|---|---:|---|---|
| Create/select database | `backend/db/schema.sql` | `CREATE DATABASE IF NOT EXISTS feedback_demo`; `USE feedback_demo` | 2–6 | Source; object catalog in `evidence/object-catalog-current.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| Ten table definitions: `app_role`, `user_account`, `student`, `faculty`, `course`, `academic_term`, `faculty_course`, `feedback`, `feedback_rating`, `feedback_audit` | `backend/db/schema.sql` | Ten `CREATE TABLE` statements, including column constraints | 30–173 | Source; `evidence/object-catalog-current.txt` lists the ten tables; historical execution is described in `TEST_RESULTS.md` | FOUND; EXECUTION EVIDENCE FOUND |
| `app_role` table | `backend/db/schema.sql` | PK `role_id`; UNIQUE, NOT NULL `role_name` | 30–33 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `user_account` table | `backend/db/schema.sql` | PK, role FK, UNIQUE email, NOT NULL columns | 35–49 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `student` table | `backend/db/schema.sql` | PK; UNIQUE user FK and student code | 52–60 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `faculty` table | `backend/db/schema.sql` | PK; UNIQUE user FK and faculty code | 63–71 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `course` table | `backend/db/schema.sql` | PK; UNIQUE course code | 74–80 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `academic_term` table | `backend/db/schema.sql` | PK and date CHECK constraints | 84–94 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `faculty_course` table | `backend/db/schema.sql` | PK, three FKs, UNIQUE faculty/course/term combination | 96–117 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `feedback` table | `backend/db/schema.sql` | PK, student/assignment FKs, UNIQUE student/assignment pair | 120–140 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `feedback_rating` table | `backend/db/schema.sql` | Composite PK, feedback FK, criterion ENUM, rating CHECK 1–5 | 142–160 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| `feedback_audit` table | `backend/db/schema.sql` | PK and action type ENUM | 162–173 | Object catalog and historical schema execution | FOUND; EXECUTION EVIDENCE FOUND |
| PK, FK, UNIQUE, CHECK, ENUM and delete restrictions | `backend/db/schema.sql` | Inline and table-level constraints across the ten table definitions; notably composite PK and rating CHECK on `feedback_rating` | 30–173 (especially 30–33, 35–49, 52–71, 84–117, 120–160) | Definitions available; direct invalid-FK/CHECK rejection is explicitly NOT EXECUTED in `TEST_RESULTS.md` | FOUND; NOT VERIFIED |
| Seed INSERT statements | `backend/db/seed.sql` | Inserts roles, accounts, profiles, courses, term, assignments, feedback, and ratings | 20–156 | Historical seed/test records are documented; this file starts by truncating tables and deletes roles | FOUND; EXECUTION EVIDENCE FOUND |
| Feedback submit/update workflow | `backend/app.js` | `/api/feedback`; existing response path updates `feedback.comment` and four rating rows in a transaction; new response inserts feedback and ratings | 99–146 | `TEST_RESULTS.md` reports submit/edit smoke-test evidence; `evidence/website-output.txt` has historical API output | FOUND; EXECUTION EVIDENCE FOUND |
| Audit effects from feedback updates | `backend/db/schema.sql`; `backend/db/programs.sql` | `trg_feedback_audit_update` inserts an audit row after update; demonstration checks count, changes comment, checks count, then restores comment | schema 286–300; programs 54–68 | Historical `evidence/programs-output.txt` / `TEST_RESULTS.md` records audit count change and restoration update | FOUND; EXECUTION EVIDENCE FOUND |
| DELETE and reset behavior | `backend/db/transactions.sql`; `backend/db/seed.sql`; `backend/db/schema.sql` | Transaction pre-cleans `DEMO-COMMIT`; seed truncates tables; schema drops and recreates project tables | transactions 47–51; seed 6–16; schema 8–27 | Source only for destructive statements; cleanup behavior is documented | FOUND; NOT VERIFIED |
| Setup instructions | `README.md`; `scripts/setup-db.ps1` | README setup; script starts local service then runs schema and seed | README 24–30; script 1–16 | Explicitly documented as resetting sample schema/data | FOUND |
| `feedback_rating` illustrative DDL excerpt | `RDBMS_Lab_Report_Output/report-source.md`; `Student_Feedback_RDBMS_Lab_Report.md` | Report excerpt for `CREATE TABLE feedback_rating`; the implementation is in `backend/db/schema.sql` | report-source 65–72; student report 279–290; implementation schema 142–160 | Equivalent schema exists; report excerpt is a shortened presentation copy, not the authoritative definition | FOUND |
| Exact temporary-course INSERT/UPDATE/DELETE example (`TEMP-REPORT-001`) | `RDBMS_Lab_Report_Output/report-source.md` | INSERT, UPDATE, DELETE wrapped in a transaction; this exact code is report-only | 73–79 | No matching `TEMP-REPORT-001` in canonical SQL. `backend/db/transactions.sql` instead uses `DEMO-COMMIT` and does not contain this CRUD sequence. | DOCUMENTATION ONLY; NOT FOUND in implementation |
| Temporary-table DDL/DML demonstration from earlier evidence work | `evidence/ddl-dml-demo.sql` | Session temporary table `lab_demo`, INSERT/UPDATE/DELETE; this is a supplementary demonstration, not the report's temporary-course example | 1–15 | Corresponding client output at `evidence/ddl-dml-actual.txt` | FOUND; EXECUTION EVIDENCE FOUND |

**Constraint note:** the report's `feedback_rating` excerpt at `Student_Feedback_RDBMS_Lab_Report.md:282–289` is close to the runtime table but omits some implementation formatting/context. Use `backend/db/schema.sql:142–160` when showing the actual definition.

## 2. Section 7 — SQL Queries and Outputs

The authoritative MySQL query file is `backend/db/queries.sql`. It has 18 numbered SELECT queries, despite older README/report prose that says 17 in places. Query headings and practical ranges:

| Report Requirement | Exact File Path | SQL Object or Statement | Line Range | Evidence Available | Status |
|---|---|---|---:|---|---|
| Query 01 — submissions with inner joins | `backend/db/queries.sql` | Student/course/faculty/term join | 5–28 | Captured query output files listed below | FOUND; EXECUTION EVIDENCE FOUND |
| Query 02 — assignments including zero responses | `backend/db/queries.sql` | LEFT JOIN and `COUNT` | 30–52 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 03 — faculty self-join | `backend/db/queries.sql` | Same-department faculty pair | 54–65 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 04 — faculty aggregates | `backend/db/queries.sql` | `COUNT(DISTINCT)`, `AVG`, `GROUP BY` | 67–80 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 05 — course aggregates | `backend/db/queries.sql` | `COUNT`, `AVG`, `GROUP BY` | 83–99 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 06 — criterion averages per assignment | `backend/db/queries.sql` | Join plus `COUNT`, `AVG`, `GROUP BY` | 102–116 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 07 — assignments meeting response threshold | `backend/db/queries.sql` | `HAVING response_count >= 5` | 119–133 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 08 — above-mean response ratings | `backend/db/queries.sql` | Scalar subquery | 136–147 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 09 — faculty with responses | `backend/db/queries.sql` | Correlated `EXISTS` | 150–161 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 10 — faculty without assignments | `backend/db/queries.sql` | Correlated `NOT EXISTS` | 164–173 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 11 — assigned/answered courses | `backend/db/queries.sql` | `UNION` set operation | 176–186 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 12 — courses without feedback | `backend/db/queries.sql` | Set-difference equivalent using `NOT EXISTS` | 189–200 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 13 — five most recent responses | `backend/db/queries.sql` | Ordered recent records, privacy-preserving comment status, `LIMIT 5` | 203–214 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 14 — term-level grouped summary | `backend/db/queries.sql` | Aggregate and `GROUP BY term_name` | 217–225 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 15 — criterion rating distribution | `backend/db/queries.sql` | Criterion/rating counts and `GROUP BY` | 228–240 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 16 — students without response to assignment 3 | `backend/db/queries.sql` | Anti-join using `NOT EXISTS` | 243–253 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 17 — summary from view | `backend/db/queries.sql` | Reads `v_assignment_summary` | 256–265 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Query 18 — analytics availability CASE | `backend/db/queries.sql` | Threshold label via `CASE` | 268–281 | Same output sets | FOUND; EXECUTION EVIDENCE FOUND |
| Matching execution output described as `evidence/query-results-current.txt` | Expected path `evidence/query-results-current.txt` | That exact root path does **not** exist | — | Equivalent named files exist at `SQL_Implementation/MySQL/query-results-current.txt`, `Student_Feedback_RDBMS_Report/evidence/query-results-current.txt`, and `RDBMS_Lab_Report_Output/evidence/query-results-current.txt`; the three files have matching hashes. Output labels queries 1–18. | NOT FOUND at claimed path; EXECUTION EVIDENCE FOUND at alternate paths |
| Other captured output | `evidence/queries-output.txt`; `evidence/queries-actual.txt` | Historical/previous task output files in root `evidence/` | 1–end | Present, but not the report's `query-results-current.txt`; do not infer that their snapshot equals a new run | EXECUTION EVIDENCE FOUND; NOT VERIFIED as fresh |

**Best read-only demonstration:** use the documented MySQL CLI command in `README.md:44–45` with `backend/db/queries.sql` and database `feedback_demo`; it executes only SELECTs. Do not label old output as a fresh run.

## 3. Section 8 — Advanced Database Features

| Report Requirement | Exact File Path | SQL Object or Statement | Line Range | Evidence Available | Status |
|---|---|---|---:|---|---|
| `v_assignment_summary` view definition | `backend/db/schema.sql` | `CREATE VIEW v_assignment_summary` | 194–237 | `backend/db/programs.sql` selects the view; object-catalog and programs output files exist | FOUND; EXECUTION EVIDENCE FOUND |
| `v_faculty_summary` view definition | `backend/db/schema.sql` | `CREATE VIEW v_faculty_summary` | 240–253 | `backend/db/programs.sql` selects the view; object-catalog and programs output files exist | FOUND; EXECUTION EVIDENCE FOUND |
| `ix_assignment_term_course` index | `backend/db/schema.sql` | Composite index on `faculty_course(term_id, course_id, faculty_id)` | 178–183 | `backend/db/programs.sql:33–39` metadata query; `object-catalog-current.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `ix_feedback_assignment` index | `backend/db/schema.sql` | Index on `feedback(assignment_id, submitted_at)` | 185–190 | `backend/db/programs.sql:33–39`; `object-catalog-current.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `sp_assignment_summary` | `backend/db/schema.sql`; invocation `backend/db/programs.sql` | Procedure definition; called for assignment 1 | schema 327–347; programs 47–49 | `programs-output.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `sp_course_summary` | `backend/db/schema.sql`; invocation `backend/db/programs.sql` | Procedure definition; called for course/term 1,1 | schema 350–373; programs 47–49 | `programs-output.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `fn_feedback_count` | `backend/db/schema.sql` | Function definition | 376–392 | `backend/db/programs.sql:50–52`; `programs-output.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `fn_criterion_average` | `backend/db/schema.sql` | Function definition | 395–end of file | `backend/db/programs.sql:50–52`; `programs-output.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `sp_cursor_faculty_summaries` cursor procedure | `backend/db/programs.sql` | Declares cursor over grouped view rows, fetches in loop, emits faculty results | 3–32 | Called at line 53; `programs-output.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| `trg_feedback_audit_insert` | `backend/db/schema.sql` | AFTER INSERT audit trigger | 271–283 | Catalog/output lists trigger; historical program evidence | FOUND; EXECUTION EVIDENCE FOUND |
| `trg_feedback_audit_update` | `backend/db/schema.sql` | AFTER UPDATE audit trigger | 286–300 | `backend/db/programs.sql:54–68` checks audit count around update; `programs-output.txt` | FOUND; EXECUTION EVIDENCE FOUND |
| Feedback date/window trigger (`trg_feedback_date_insert`) | `backend/db/schema.sql` | BEFORE INSERT trigger; rejects if `CURDATE()` is outside feedback window | 303–324 | `object-catalog-current.txt` and historical output record closed-window rejection | FOUND; EXECUTION EVIDENCE FOUND |
| Advanced invocation/verification block | `backend/db/programs.sql` | Cursor create, index metadata, view selects, CALLs, function selects, trigger update check | 1–68 | `evidence/programs-output.txt`; `Student_Feedback_RDBMS_Report/evidence/programs-output.txt`; report test notes | FOUND; EXECUTION EVIDENCE FOUND; historical |
| Duplicate MySQL implementations | `SQL_Implementation/MySQL/`, `Student_Feedback_RDBMS_Report/SQL_Implementation/MySQL/`, `RDBMS_Lab_Report_Output/SQL_Implementation/MySQL/` | Schema, seed, queries, programs, and transactions are byte-identical to root `backend/db/` copies | See rows above | Hash comparison confirms exact copies for those five SQL files | FOUND |

**Runtime authority:** `README.md` and `scripts/setup-db.ps1` point to root `backend/db/`. Use root paths for review and execution. `backend/db/schema.sql` drops existing objects (lines 8–27); the setup script then runs the truncating seed. Do not use setup as a non-destructive screenshot command.

## 4. Section 9 — Transaction Management and Security

| Report Requirement | Exact File Path | SQL Object or Statement | Line Range | Evidence Available | Status |
|---|---|---|---:|---|---|
| `START TRANSACTION`, UPDATE, `ROLLBACK` | `backend/db/transactions.sql` | Temporary term label change, inspect, rollback, inspect restored value | 7–22 | `evidence/transactions-output.txt`; `TEST_RESULTS.md` describes historical result | FOUND; EXECUTION EVIDENCE FOUND; historical |
| `SAVEPOINT`, second update, `ROLLBACK TO SAVEPOINT`, final rollback | `backend/db/transactions.sql` | Course-title changes with savepoint rollback | 25–44 | `evidence/transactions-output.txt` | FOUND; EXECUTION EVIDENCE FOUND; historical |
| `COMMIT` | `backend/db/transactions.sql` | Deletes an existing `DEMO-COMMIT` row if present, inserts it, commits, selects it | 47–70 | `evidence/transactions-output.txt` records committed row | FOUND; EXECUTION EVIDENCE FOUND; historical |
| `GRANT`, `SHOW GRANTS`, `REVOKE`, post-revoke `SHOW GRANTS` | `backend/db/privileges.sql` | Creates temporary reader, grants SELECT on view, checks grants before/after revoke, drops user | 2–16 | `evidence/privileges-output.txt` and `TEST_RESULTS.md` | FOUND; EXECUTION EVIDENCE FOUND; historical |
| Exact requested `evidence/transactions-output.txt` path | `evidence/transactions-output.txt` | Present, concise captured transaction output | 1–end | Does not show every SQL statement; report audit treats it as historical | EXECUTION EVIDENCE FOUND; NOT VERIFIED as fresh |
| Extra transaction log from prior evidence task | `evidence/transactions-actual.txt` | Client transcript for a temporary-table transaction demonstration | 1–end | Present but is separate from the canonical report script | EXECUTION EVIDENCE FOUND |
| Oracle transaction/privilege example | `backend/db/oracle/05_transactions_privileges.sql` | Oracle savepoint/commit/rollback examples; GRANT/REVOKE are commented | 1–93 | Documentation says Oracle scripts are unexecuted | FOUND; NOT VERIFIED |

**Safety:** `backend/db/transactions.sql` is not fully harmless on the working database: it deletes `DEMO-COMMIT` before inserting the replacement and leaves a committed row. `backend/db/privileges.sql` creates a named account with a literal demo password. For a live screenshot, use a disposable clone and avoid exposing credentials.

## 5. Section 10 — NoSQL Component

| Report Requirement | Exact File Path | SQL Object or Statement | Line Range | Evidence Available | Status |
|---|---|---|---:|---|---|
| JSON with `facultyCode`, `courseCode`, `term`, `responseCount`, `criterionAverage` | `Student_Feedback_RDBMS_Lab_Report.md` | Inline illustrative aggregate dashboard document | 465–471 | Explicitly labeled illustrative; report states no persistence/integration | DOCUMENTATION ONLY |
| Same report content | `Lab_Report.md` | Inline JSON aggregate example | 188–195 (JSON at 195) | Documentation example only | DOCUMENTATION ONLY |
| Alternate proposed NoSQL document | `RDBMS_Lab_Report_Output/report-source.md` | JSON uses term/courseCode/facultyId/responseCount/criteria/generatedAt; not the same field shape | 288–301 | Explicitly proposed only | DOCUMENTATION ONLY |
| Standalone JSON file | `evidence/sql_screenshots/NoSQL_Illustrative_Sample.json` | Supplementary illustrative sample from previous evidence task; its keys differ from the exact report example | 1–17 | File itself labels it illustrative | FOUND; DOCUMENTATION ONLY |
| Actual NoSQL database/driver/service | Project tree/configuration | No NoSQL connection, service, or persistence implementation found; reports explicitly disclaim one | — | `TEST_RESULTS.md` says NOT EXECUTED | NOT FOUND |

The exact five requested field names appear in report Markdown, not in a database collection or an original standalone project JSON fixture. Do not claim MongoDB/Redis was implemented.

## 6. Oracle-Compatible SQL Files

| Report Requirement | Exact File Path | SQL Object or Statement | Line Range | Evidence Available | Status |
|---|---|---|---:|---|---|
| Oracle schema, tables, constraints, views, indexes | `backend/db/oracle/01_schema.sql` | Ten Oracle table definitions; two indexes and two views | tables 64–349; indexes 351–364; views 366–417 | No Oracle execution output; README says Oracle not installed/run | FOUND; NOT VERIFIED |
| Oracle seed | `backend/db/oracle/02_seed.sql` | Fixture inserts | 1–632 | Source only | FOUND; NOT VERIFIED |
| Oracle stored procedures/functions/triggers | `backend/db/oracle/03_programs.sql` | Two procedures, two functions, three triggers including `trg_feedback_window` | 1–48, 49–97, 98–115, 116–142, 143–162, 163–182, 183–221 | Source only; Oracle is documented untested | FOUND; NOT VERIFIED |
| Oracle demonstration and explicit cursor | `backend/db/oracle/04_demo.sql` | Invocation/output blocks and explicit cursor | cursor 41–66; output calls at 22,53; commit at 88 | Source only | FOUND; NOT VERIFIED |
| Oracle transactions and privileges | `backend/db/oracle/05_transactions_privileges.sql` | Savepoint/commit/rollback; GRANT and REVOKE examples are commented | 1–94 | Source only; no Oracle output | FOUND; NOT VERIFIED |
| Oracle retrieval queries | `backend/db/oracle/06_queries.sql` | Queries 01–17 | headings at 2,19,39,45,70,95,116,123,149,161,171,179,191,202,223,232,243; final query 243–247 | Source only; no Oracle output | FOUND; NOT VERIFIED |
| Oracle mirror copies | `SQL_Implementation/Oracle-unverified/`, `Student_Feedback_RDBMS_Report/SQL_Implementation/Oracle-unverified/`, `RDBMS_Lab_Report_Output/SQL_Implementation/Oracle-unverified/` | Separate copied Oracle dialect source set | filenames `01_schema.sql` through `06_queries.sql` (also `04_demo.sql`) | Not evidence of execution; README marks Oracle unverified | FOUND; NOT VERIFIED |

Oracle and MySQL are separate dialects. The website/runtime uses MySQL; the Oracle files must not be described as tested.

## 7. Missing Files or Evidence

- `evidence/query-results-current.txt` does **not** exist at the exact root path named in the report.
- Matching `query-results-current.txt` files do exist at `SQL_Implementation/MySQL/query-results-current.txt`, `Student_Feedback_RDBMS_Report/evidence/query-results-current.txt`, and `RDBMS_Lab_Report_Output/evidence/query-results-current.txt`. The copies have the same hash and contain output labeled Query 1–18. They are captured output snapshots, not proof of a new run.
- `evidence/transactions-output.txt`, `evidence/programs-output.txt`, and `evidence/privileges-output.txt` exist. Their associated test documentation describes historical runs; do not present them as freshly executed during this inspection.
- There is no implementation file containing the exact `TEMP-REPORT-001` course INSERT/UPDATE/DELETE transaction. It is a report example only.
- The `feedback_rating` relation is implemented; its report excerpt is only a shortened depiction of `backend/db/schema.sql`.
- No NoSQL database implementation/output exists. The document is illustrative.
- Oracle scripts exist, but project documentation marks them unexecuted/unverified.
- Older `README.md:39` and `Lab_Report.md:152` call the MySQL query set 17 queries; current `backend/db/queries.sql` contains 18 numbered queries. Prefer the source file's current count.
- Root and mirrored MySQL `privileges.sql` files differ. The root runtime file is `backend/db/privileges.sql`; inspect its account literal before any execution. Do not copy its password into screenshots.

## 8. Recommended Screenshot Plan

No screenshots were taken for this mapping. The following is the minimum practical plan I recommend after preparing a disposable database/session and confirming the output fits legibly. Each screenshot should show the real MySQL client/editor, the actual statement, and its returned rows/status. Never run reset, seed, trigger-update, transaction-commit, or account scripts against the only project database just to get a screenshot.

| Screenshot | Exact source and commands/results to show | Notes |
|---|---|---|
| 01 — DDL and constraints | `backend/db/schema.sql`: `CREATE DATABASE`/`USE`, representative `CREATE TABLE` statements (including PK/FK/UNIQUE/CHECK), plus actual `SHOW CREATE TABLE feedback_rating` / catalog result in a disposable schema | Do not execute the complete schema against the live project; it drops objects. Ten tables can be shown in editor with table/catalog output. |
| 02 — Seed and DML | `backend/db/seed.sql` INSERT examples; `backend/app.js:110–119` feedback edit UPDATE; disposable transaction showing the report's temporary-course INSERT/UPDATE/DELETE only if separately set up in a clone | `backend/db/seed.sql` truncates. The `TEMP-REPORT-001` example is report-only; label it as a disposable demonstration, not canonical SQL. |
| 03 — Queries 01–06 | `backend/db/queries.sql:5–116`: joins, left join, self-join, aggregate/grouping; show each actual result | Run only the read-only query file on the intended dataset. |
| 04 — Queries 07–12 | `backend/db/queries.sql:119–200`: HAVING, scalar/correlated subquery, EXISTS/NOT EXISTS, UNION, set difference | Preserve empty results if returned. |
| 05 — Queries 13–18 | `backend/db/queries.sql:203–end`: recent rows, term summary, rating distribution, anti-join, view query, CASE threshold | 3 query screenshots is a readable compromise for all 18 query/output pairs. |
| 06 — Views, indexes, routines, cursor | `backend/db/schema.sql:178–253,327–end`; `backend/db/programs.sql:33–53`; show view SELECTs, index metadata SELECT, both CALLs, function SELECT, cursor CALL | The invocations/results are already grouped in `backend/db/programs.sql`; screenshot only after verifying outputs against the current snapshot. |
| 07 — Triggers | `backend/db/schema.sql:271–324`; show all three trigger definitions and safe test result in a disposable clone | `backend/db/programs.sql:59–68` updates a real feedback comment and adds audit entries; do not run on the working DB for a screenshot. |
| 08 — Transactions and security | `backend/db/transactions.sql:7–70`; `backend/db/privileges.sql:2–16`; show before/after SELECT values and grant listings | Run on a disposable clone/account. `DEMO-COMMIT` cleanup pre-deletes that code and commit persists it; privilege script contains a literal password. |
| 09 — NoSQL illustration | `Student_Feedback_RDBMS_Lab_Report.md:463–488` or `Lab_Report.md:188–195`; show JSON in editor with “Illustrative only — no NoSQL service” visible | Do not show this as a database execution or claim integration. |

**Execution commands already documented:** from PowerShell, the project README gives `Get-Content db\programs.sql -Raw | & 'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe' --host=127.0.0.1 --port=3307 --user=root --batch --raw feedback_demo` (`README.md:44–45`). Replace `backend\db\programs.sql` with `backend\db\queries.sql` only for read-only query output. Use a disposable clone before any write-capable script.

### Isolated execution completed after this map was written

To make the SQL available for review without resetting the working schema, copies of the six canonical MySQL scripts were run against the separate `feedback_demo_lab` schema. Only schema/account names were rewritten in the execution copies. Run order and PASS results are recorded in `evidence/sql_run_demo/RUN_STATUS.md`; statements and client output are in the paired `*_isolated.sql` and `*_output.txt` files. The temporary SQL account was dropped. Verification showed the original `feedback_demo` still had 11 feedback rows, 44 ratings, 3 courses, and 29 audit rows; the isolated schema has 10 tables, 9 seeded feedback rows, and the committed demonstration course. Oracle scripts were not run.
