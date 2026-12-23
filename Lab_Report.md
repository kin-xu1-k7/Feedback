# Student Feedback and Faculty Performance Analysis System

**RDBMS Lab Project Report**

| Cover Page Field | Details |
|---|---|
| Project Title | Student Feedback and Faculty Performance Analysis System |
| Department | Computer Science and Engineering |

# Abstract and Objectives
This project models course feedback using MySQL 8.0 for its local role-based website and supplies a separate Oracle schema and PL/SQL artifact set for the assignment's explicitly named dialect. Its normalized schema links accounts and roles to student or faculty profiles, courses, terms, teaching assignments, feedback, and criterion ratings. Database constraints prevent duplicate student-assignment responses and invalid rating ranges. Both dialect sets define views and indexes; MySQL stored programs were executed locally, while Oracle scripts are supplied but unverified because Oracle Database is unavailable in this environment. The website includes an interactive landing page, student task progress, threshold-protected cumulative faculty and criterion trends with response-volume context, same-term course comparison, accessible chart tables, and role-specific guided tours. Faculty analytics suppresses results below five responses. Only executed checks are reported as verified.

## Objectives

1. Model the feedback domain and normalize it through 3NF.
2. Enforce referential, uniqueness, rating, and feedback-window rules.
3. Provide reproducible sample data and at least 15 distinct retrieval queries.
4. Demonstrate views, indexes, procedures, functions, a cursor, triggers, transactions, privileges, and a NoSQL example.
5. Connect a local website to real database records and derived analytics.

# Problem Statement and Scope

## Scope of the Work

The application stores fictional course feedback and calculates faculty/course aggregates. A student profile can submit one response for each faculty-course-term assignment. Each response contains four required 1â€“5 criteria and an optional comment. Faculty accounts see aggregates only when a group has at least five responses. The database, query set, and stored programs demonstrate RDBMS lab concepts. The work does not claim that feedback is a complete or objective measure of teaching quality.

## User Scenarios

A student signs in, checks assigned courses and feedback deadlines, tracks submitted and pending tasks, and submits or edits ratings. A faculty member signs in and sees assignment response counts, criterion averages, and a response-weighted performance summary based on qualifying assignments. Coordinators and administrators can create courses, assign course offerings to active faculty and terms, filter aggregate assignment summaries, and export the visible aggregate data. An evaluator runs numbered retrieval queries and database program scripts. Seeded examples include six responses (threshold met), three responses (suppressed), and a zero-response assignment.

## Problem Statement

Feedback needs consistent links to the correct student, instructor, course, and term. This project stores those relationships as keys and derives summaries from individual criterion ratings. Figure 1 depicts browser â†’ Node.js API â†’ MySQL 8.0. The server performs login, authorization, validation, and database calls; the database enforces keys, uniqueness, checks, views, and triggers.

## User and System Scope

**Table 1. Functional requirements.** Users authenticate by seeded account and role; students retrieve eligible tasks with feedback close dates, see submission progress, and submit/edit four ratings; faculty view private aggregate assignment results, criterion trends, and threshold-qualified performance history; coordinators and administrators compare qualifying course averages within a selected term, filter aggregates, export aggregate CSV, create/list courses, and assign courses to faculty and terms. Chart points have accessible data tables, and each signed-in role can open a contextual dashboard tour. The API enforces roles and provides health, validation, and permission errors. Reference-data maintenance is limited to creating/listing courses and creating teaching assignments; update/delete operations and account management are not implemented.

## Use Case Scenarios

**Student feedback:** sign in â†’ select an eligible assignment â†’ rate clarity, engagement, preparedness, helpfulness â†’ optional comment â†’ server validation â†’ atomic database write â†’ confirmation. An existing student-assignment record follows the edit path; the unique key prevents a second record.

**Faculty summary:** sign in â†’ server determines faculty identity â†’ load assignment summaries â†’ select a course or term filter â†’ review response-count bars and criterion averages; groups below five show a suppression message. Individual feedback identity is excluded.

**Coordinator / administrator overview:** sign in â†’ load permitted aggregate assignment summaries â†’ filter records by faculty, course, or term â†’ review assignment coverage, threshold-qualified performance and same-term course comparison â†’ export the filtered aggregate rows. The course setup panel creates a course and assigns an offering to an active faculty member and existing term. These roles do not receive user-role totals because the current API does not provide an account census.

**Evaluator:** reset/seed local database â†’ run SQL scripts â†’ inspect outputs, keys, views, indexes, stored routines, transactions, and GRANT/REVOKE results.

## Proposed System Architecture

![Three-layer architecture from browser presentation through Node.js API to the MySQL database](docs/system-architecture.png)

**Figure 1. Three-layer system architecture.** The browser calls the Node.js API, which handles sessions, authorization, validation, and data requests to MySQL 8.0. The backend queries through the locally installed MySQL CLI. `GET /health` checks database connectivity. The UI overhaul reuses the existing architecture and API; it adds no database tables or external frontend libraries.

**Request and response path.** The browser loads the interface from `frontend/public/index.html` and sends HTTP requests to the same local Node.js server. The page uses JSON API calls for actions such as login, loading student tasks, retrieving aggregate analytics, and submitting feedback. In `backend/app.js`, the request handler identifies the route, reads and validates input, checks the signed session and the role allowed for that route, and then invokes the database helper. The helper `q()` calls the installed MySQL client executable with the configured host, port, account, and schema, then returns query output for the route to parse and serialize as JSON. The browser receives that JSON and updates the relevant page. The `/health` route runs `SELECT 1` through the same helper and returns a database-connected status only if that query succeeds.

For sign-in, the server retrieves the account and role by email, verifies the submitted password against the stored scrypt hash, and issues a signed, HttpOnly, SameSite cookie with an expiry and CSRF token. Protected routes validate the session and role on the server. Write requests also check the CSRF token. Feedback writes validate all four ratings and the assignment ID before database access; inserting feedback and its criterion rows is grouped in one database transaction. MySQL uniqueness and check constraints remain a second integrity layer. SQL string values are escaped by the local `lit()` helper, and numeric inputs are validated before they are placed in SQL. This implementation is limited to a local demonstration: it invokes the CLI synchronously and does not use a pooled Node database driver or prepared-statement API.

The analytics dashboard includes response comparison, coverage map, faculty performance, and criterion insight visuals built from authorized API results. The website's trend view calculates cumulative means from dated feedback for assignments that individually meet the five-response minimum and shows response counts alongside the line; the aggregate endpoint omits earlier below-threshold points. Course/term filters (and faculty filters for coordinator/administrator roles) update summary cards, charts, timeline, insight cards, and CSV export rows. Student task responses include the term's feedback close date; the student's completion ring and progress bar are calculated from that student's task statuses. These website visuals do not use hard-coded dashboard statistics. Figures 3, 4, and 5 are generated from captured database/API output; the website charts are generated at runtime from API results.

## Website Functions and Analytics

The public landing page introduces the actual feedback workflow, role-specific capabilities, and sign-in entry point. Its navigation links to platform, workflow, and role sections. Lightweight reveal transitions and a small inline vector illustration provide visual interest; reduced-motion settings disable reveal animation and smooth scrolling.

The student progress graphic counts submitted tasks among the tasks returned for the signed-in student. Task cards display actual feedback closing dates. The course offering workflow connects a selected existing course, active faculty account, and academic term through the existing `FACULTY_COURSE` relation. It creates no new database tables; the database uniqueness and foreign-key constraints still apply.

Faculty dashboards summarize only the signed-in faculty member's assignments. Coordinator and administrator dashboards summarize the assignments returned by their authorized aggregate endpoint. Their course, term, and faculty selectors filter these returned records. The response coverage map displays assignment counts and threshold readiness. The performance time-series chart plots cumulative average ratings beside cumulative response counts; the API emits a point only after its assignment reaches five responses. Criterion trends show cumulative values for each of the four criteria, with the same threshold. Both charts provide keyboard-focusable SVG points and an expandable data table. Coordinator/admin course comparison selects a term and calculates course averages only from assignment groups individually meeting the threshold. The feedback cycle timeline uses actual term dates/status returned by the API. Aggregate CSV export includes assignment-level counts and qualifying averages only; student identities and comments are excluded. A role-specific guided tour highlights the signed-in user's actual dashboard sections. Loading/error/empty states and the course catalogue reuse the responsive visual system.

Figure 4 records the current authorized API snapshot in `evidence/faculty-performance.json`. In this snapshot, Dr. Meera Rao's CSE201 assignment has six responses and an overall mean of 4.08/5; Prof. Kabir Sen has no assignment meeting the five-response minimum, so the chart does not display an average for him. This is a small sample demonstration and should not be read as a statistically reliable faculty ranking.

![Threshold-aware faculty performance chart generated from the captured aggregate API snapshot](docs/faculty-performance.png)

**Figure 4. Faculty performance snapshot from authorized aggregate data.** Bars show response-weighted means from qualifying assignments only. Prof. Kabir Sen's average is suppressed because none of his assignments meets the five-response minimum. Snapshot source: `evidence/faculty-performance.json`.

The live trend API derives cumulative averages by assignment and date from stored feedback timestamps and criterion rows. It returns a point only once five cumulative responses are present. The captured data contains two qualifying points: 4.00/5 at five responses on 9 October 2026, then 4.08/5 at six responses on 10 October 2026. Criterion values at those dates are retained in the API evidence. Course comparison correctly shows one qualifying course for the seeded term today; a multi-course comparison appears when another course assignment meets the threshold.

**Table 5. Captured cumulative rating output from the authorized analytics API.**

| Date | Responses | Overall / 5 | Clarity | Engagement | Preparedness | Helpfulness |
|---|---:|---:|---:|---:|---:|---:|
| 9 Oct 2026 | 5 | 4.00 | 3.40 | 5.00 | 3.40 | 4.20 |
| 10 Oct 2026 | 6 | 4.08 | 3.50 | 5.00 | 3.50 | 4.33 |

![Cumulative faculty feedback trend with response counts from actual aggregate API output](docs/performance-trend.png)

**Figure 5. Cumulative feedback trend and response volume.** The line shows average ratings on a 0 to 5 scale; bars show cumulative qualifying responses. This is feedback data, not stock-market data or a faculty ranking. Values are hidden before the five-response minimum. Source: `evidence/performance-trend.json`.

Participation percentages, user counts by role, rating distributions, and department heatmaps are not displayed because the database/API do not provide eligible-student denominators, an account census, or supported department-level comparisons. Browser viewport and animation behavior were not visually inspected in this environment.

# Software and Hardware Requirements

## Software and System Requirements

The local demonstration uses fictional records, hashed passwords, signed HttpOnly SameSite cookies, CSRF checks for writes, server-side rating validation, SQL value escaping, and non-detailed API errors. The UI uses responsive CSS, keyboard focus styling, accessible chart descriptions, and reduced-motion support. Schema changes are reproducible from scripts. This has not received a production security audit. The API uses the installed MySQL CLI via a subprocess because package downloads were unavailable; this local-only design is not suitable for an exposed or multi-user production service.

**Table 2. Software requirements.** Windows 10/11; Node.js 24.20 verified; MySQL Community Server 8.0.46 installed; PowerShell; desktop Microsoft Word available for report generation. No npm libraries are required. Minimum RAM/storage benchmarks were not measured and are not claimed.

**Hardware:** Windows 10/11 computer capable of running the listed Node.js and MySQL versions. A minimum RAM or storage requirement was not measured and is not specified.

# ER Diagram

## Entities, Attributes, Relationships and Cardinalities

**Figure 2. ER model.** `docs/ER_Diagram.mmd` gives entities, key attributes, and cardinalities. Each account has a role; student/faculty profiles link one-to-one to accounts. Faculty, course, and term meet in `FACULTY_COURSE`. A student submits feedback for an assignment. A feedback row has four criterion-rating rows. Feedback has one student and one assignment; the unique pair prevents duplicate submissions.

The Mermaid ER diagram source is `docs/ER_Diagram.mmd`. It defines APP_ROLE, USER_ACCOUNT, STUDENT, FACULTY, COURSE, ACADEMIC_TERM, FACULTY_COURSE, FEEDBACK, FEEDBACK_RATING, and FEEDBACK_AUDIT. Each account has one role; student and faculty profiles each link one-to-one with a user account. Faculty, course, and term each relate one-to-many to FACULTY_COURSE. A student can submit many feedback records, and an assignment can receive many feedback records. Each feedback record has exactly four criterion rating rows and can have multiple audit events.

# Relational Schema and Normalization

## Tables, Primary Keys and Foreign Keys

The full relation list with keys is in `docs/relational-schema.md`; DDL is in `backend/db/schema.sql`. Main uniqueness rules: account email; student/faculty codes; course code; faculty-course-term assignment; and student-assignment feedback. Foreign keys use `RESTRICT` to protect history. `FEEDBACK_RATING` has composite primary key `(feedback_id,criterion)` and a 1 to 5 check. A trigger checks the current feedback date window before insertion. Dates must meet term consistency checks.

## Functional Dependencies and Normalization to 3NF

Functional dependencies: `role_id -> role_name`; `user_id -> role_id,email,display_name,password_hash,active`; `student_id -> user_id,student_code,program`; `faculty_id -> user_id,faculty_code,department`; `course_id -> course_code,title,department`; `term_id -> term_name and term dates`; `assignment_id -> faculty_id,course_id,term_id`; `feedback_id -> student_id,assignment_id,comment,timestamps`; `(feedback_id,criterion) -> rating`.

**1NF:** Each field is scalar; criterion scores occupy separate rows. **2NF:** `FEEDBACK_RATING.rating` depends on the complete composite key `(feedback_id,criterion)`. **3NF:** Role labels, profile data, course and term descriptions are stored in their own tables; feedback stores only its own attributes and keys. Therefore non-key attributes depend on the key, the whole key, and nothing but the key.

# Database Implementation (DDL and DML)

## DDL, Constraints and Sample Data



Verified DBMS: MySQL Community Server 8.0.46. Tooling: MySQL command-line client, Node.js 24.20, PowerShell. `backend/db/schema.sql` creates ten relations, views, indexes, three triggers, two procedures and two functions; the cursor procedure is in `backend/db/programs.sql`. A parallel Oracle-compatible schema and source set is in `backend/db/oracle/`: `01_schema.sql`, `02_seed.sql`, `03_programs.sql`, `04_demo.sql`, `05_transactions_privileges.sql`, and `06_queries.sql`. The Oracle scripts define equivalent tables, views, indexes, PL/SQL procedures/functions, explicit cursor block, triggers, transactions, privilege examples, and query exercises; they have not been executed. DML examples include INSERT in seed and live submission, UPDATE in feedback editing and trigger verification, and DELETE of the temporary committed course during cleanup/reset; no feedback rows are deleted in normal operation.

**Frontend/backend/database connection.** The frontend source is `frontend/public/index.html`; it contains the browser interface and calls API routes served from `backend/app.js`. The backend serves that page, handles API requests and security checks, and uses the MySQL command-line client installed at `C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe` to execute database statements against `feedback_demo`. Connection values can be set through the server-side `.env` values `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DATABASE`; the defaults are loopback host `127.0.0.1`, port `3307`, local `root`, and database `feedback_demo`. They are read only by Node.js and are not sent to frontend code. The Oracle scripts are an independent lab source set and are not connected to the website backend.

For review, the database choice and source can be demonstrated directly: `backend/db/schema.sql` contains MySQL DDL and stored objects; `backend/db/seed.sql` contains fictional sample records; `backend/db/queries.sql` contains the numbered retrieval queries; `backend/db/programs.sql` invokes the MySQL programs and checks views/indexes/triggers; `backend/app.js` contains the server routes and CLI connection helper. `backend/db/oracle/` contains the separate Oracle dialect files. MySQL outputs are recorded under `evidence/`; the Oracle scripts have no execution evidence because they were not run in an Oracle environment.

The deterministic seed has seven students, two faculty, two courses, one term, three assignments, and nine initial feedback records. Assignment counts are six, three, and zero. Four criterion rows are stored per response. The tested live workflow created an additional response on assignment three; running the documented setup resets that demonstration write.

## Sample Data and Query Output

**Table 4. Seeded output.** `v_assignment_summary`: Dr. Meera Rao / CSE201 / Fall 2026: 6 responses, mean 4.50; Prof. Kabir Sen / CSE201 / Fall 2026: 3 responses, mean 4.50; Dr. Meera Rao / CSE205 / Fall 2026: 0 responses, no mean. These values were read from MySQL. Detailed command output is in `evidence/`.

![Seeded database feedback chart showing assignment response counts and CSE201 criterion averages](docs/feedback-visualization.png)

**Figure 3. Seeded feedback summary visualization.** The left panel compares actual seeded assignment counts and marks the five-response minimum. The right panel shows the four verified criterion averages for the CSE201 assignment with six responses. Three-response and zero-response groups have no displayed average because they are below the analytics threshold. Source output: `evidence/programs-output.txt` and `evidence/queries-output.txt`.

# SQL Queries and Outputs

## Query Coverage and Output

`backend/db/queries.sql` contains 17 numbered, distinct MySQL queries and was executed against the local seed. The query set covers joins, outer joins, self-join, aggregate functions, `GROUP BY`, `HAVING`, scalar and correlated subqueries, `EXISTS`, `NOT EXISTS`, `UNION`, set difference, anti-joins, and views. The query descriptions are listed below. `backend/db/oracle/06_queries.sql` provides corresponding Oracle SQL syntax, including Oracle row limiting; it is NOT RUN. `backend/db/programs.sql` tests `v_assignment_summary` and `v_faculty_summary`; observed seeded outputs include response counts 6 and 3 with 4.50 overall means. Index metadata output confirmed `ix_assignment_term_course(term_id,course_id,faculty_id)` and `ix_feedback_assignment(assignment_id,submitted_at)`.



1. Student submissions with course, faculty, and term using inner joins.
2. Include assignments with no response using a left outer join.
3. Pair faculty colleagues in the same department using a self-join.
4. Faculty response count and mean rating.
5. Course-level response counts and averages.
6. Criterion averages by assignment.
7. Assignments with at least five responses using HAVING.
8. Feedback above the overall rating mean using a scalar subquery.
9. Faculty with responses using EXISTS.
10. Faculty with no assignment using NOT EXISTS.
11. Set union of courses with assignments and courses with responses.
12. Assigned courses without feedback using set difference.
13. Most recent responses with an optional comment.
14. Term-level summaries across faculty and courses.
15. Rating distribution by criterion.
16. Students who have not responded for an assignment using an anti-join.
17. Course and response summaries from a tested view.

# Advanced Database Features

## Views, Indexes, Procedures, Functions, Cursor and Triggers

`sp_assignment_summary(1)` returned four criterion averages: clarity 4.00, engagement 5.00, preparedness 4.00, helpfulness 5.00. `sp_course_summary(1,1)` returned nine responses and overall 4.50. `fn_feedback_count(1)` returned six; `fn_criterion_average(1,'clarity')` returned 4.00. `sp_cursor_faculty_summaries()` processed both faculty, returning counts six and three. In the captured trigger run, the audit count for feedback 1 increased from three to four after an UPDATE; the follow-up restoration UPDATE generated another audit row. The third trigger rejects feedback inserts outside the feedback window; both the database SQLSTATE and API HTTP 400 paths were verified.

MySQL stored routines use SQL/PSM and are not Oracle PL/SQL. MySQL source is in `backend/db/programs.sql` and `backend/db/schema.sql`. Equivalent Oracle procedure, function, cursor, and trigger source is in `backend/db/oracle/03_programs.sql`; invocation and trigger checks are in `backend/db/oracle/04_demo.sql`. Oracle tests are NOT RUN because the Oracle engine is absent. The Oracle seed uses the same feedback threshold cases: six responses, three responses, and zero responses.

# Transaction Management and Security

## Transactions, GRANT and REVOKE

`backend/db/transactions.sql` was executed. A temporary term update showed the temporary value before rollback and `Fall 2026` afterward. Savepoint test returned the first temporary course title after rolling back the second change. COMMIT persisted the `DEMO-COMMIT` course. Reseed removes it. `backend/db/privileges.sql` ran as local root: `SHOW GRANTS` displayed SELECT on the summary view, then after REVOKE showed only USAGE; the temporary user was dropped. Oracle transaction and GRANT/REVOKE examples are in `backend/db/oracle/05_transactions_privileges.sql`; the privilege commands are commented and neither feature was run in Oracle.

# NoSQL Component

## Aggregate Dashboard Document Example

Illustrative document for a separately cached, aggregate-only dashboard card (not persisted and not used for app analytics):

```json
{"facultyCode":"F100","courseCode":"CSE201","term":"Fall 2026","responseCount":6,"criterionAverage":{"clarity":4.0,"engagement":5.0,"preparedness":4.0,"helpfulness":5.0}}
```

# Testing and Results



**Table 3. Test evidence and status.** PASS means executed in this environment; NOT RUN means not tested. Database scripts and stored objects were executed as documented. Website checks include JavaScript syntax, home/health endpoints, role API data, and the aggregate history query. Browser-driven interaction, filter selection, tour operation, and responsive visual inspection remain unverified. The initial web submit implementation exposed a separate-connection transaction issue; it was corrected to run feedback plus all four ratings in one CLI connection transaction, then retested successfully.

| ID | Input / precondition | Expected result | Actual result | Status |
|---|---|---|---|---|
| DB-01 | Setup script | Schema and deterministic seed load | Script completed; assignments seeded | PASS |
| DB-02 | Query script | 15+ relevant retrieval outputs | 17 queries execute | PASS |
| DB-03 | View/index/program script | Outputs and metadata returned | Both views/indexes; routines and cursor returned output | PASS |
| DB-04 | Update feedback | Audit count increases | Captured run count changed 3 to 4; restore UPDATE also created an audit row | PASS |
| DB-05 | Transactions | rollback/savepoint/commit states match | Observed expected values | PASS |
| DB-06 | GRANT, inspect, REVOKE, inspect | privilege added then removed | SHOW GRANTS confirmed both states | PASS |
| DB-07 | Oracle schema, seed, 17 queries, PL/SQL programs, transactions, privileges | Oracle artifacts compile and produce expected outputs | Oracle scripts are included but Oracle Database/SQL Developer are unavailable in this environment | NOT RUN |
| WEB-01 | `/health` | database connected | Local health endpoint checked | PASS |
| WEB-02 | Valid student login and task list | student session, open tasks, and edit values | Login worked; three open tasks listed with submitted status and current ratings/comments | PASS |
| WEB-03 | Submit valid assignment feedback | confirmation and four ratings stored | confirmation; assignment count became 1; four rows | PASS |
| WEB-04 | Wrong password | 401, safe message | Incorrect password returned HTTP 401 | PASS |
| WEB-05 | Invalid rating and duplicate edit | reject invalid; edit same row | Rating 6 returned 400; second assignment post returned edit confirmation; one feedback row and four rating rows remained | PASS |
| WEB-06 | Faculty threshold analytics | 6 visible, 3 suppressed | Faculty APIs showed 6 visible and 3 suppressed; criterion aggregates returned | PASS |
| WEB-07 | Coordinator/admin course management and filters | authorized course create/list, teaching assignment, and aggregate filtering | Course creation/list and API course+term filtering were exercised. UI includes faculty/course/term selectors and course offering creation, but browser interaction was not tested; update/delete remain absent | PARTIAL |
| WEB-08 | closed window / unauthorized routes | safe rejection | Closed-window HTTP 400; student analytics HTTP 403; inactive account HTTP 401; invalid CSRF HTTP 403; logout cleared the session (next request 401) | PASS |
| WEB-09 | Read-only smoke check for all roles | role-specific routes return authorized data | Home 200; health 200/database connected; student tasks 200 (4); faculty analytics 200 (2 groups, 7 responses); coordinator/admin analytics 200 (4 groups, 10 responses) and courses 200 (3 records); student analytics 403 | PASS |
| WEB-10 | Coordinator creates a course offering | valid offering is visible as a student task; duplicate assignment is rejected | API created CSE206 / web dev for Prof. Kabir Sen in Fall 2026 (201); duplicate returned 409; student task list then included the offering; invalid input returned 400; student access to reference data returned 403 | PASS |
| WEB-11 | Request coordinator aggregate trend | Only cumulative points with at least five responses are returned, with criterion data | API returned 9 Oct (5 responses, 4.00 overall) and 10 Oct (6, 4.08); four cumulative criterion averages were present per point; lower-response assignments produced no points | PASS |
| UI-02 | Frontend and backend JavaScript syntax | both scripts parse | `node --check` passed on extracted page script and `backend/app.js`; no lint or automated test script is configured | PASS |
| UI-03 | Course/term/faculty filter selection and reset | charts, KPI tiles, and cards update and reset | Implemented client-side over authorized aggregate API data; interactive browser selection was not available for verification | NOT RUN |
| UI-04 | Same-term course comparison, criterion trends, response-volume chart, data tables, keyboard navigation | Controls update actual aggregate data; keyboard/table access is usable | Implemented with term and assignment selectors, threshold-qualified data, focusable SVG points, and expandable tables; browser interaction/accessibility was not exercised | NOT RUN |
| UI-05 | Role-specific guided tour | Tour highlights real role dashboard sections and supports back/next/exit/Escape | Student, faculty, coordinator, and administrator step sequences implemented; not exercised in a browser | NOT RUN |
| DOC-01 | Word report cover and requested section order | DOCX generated with cover and heading styles; Word COM was unavailable for visual inspection | PARTIAL |
| UI-01 | Browser screenshot/mobile width/reveal animation | genuine visual inspection at desktop and mobile widths | Not captured or visually inspected; browser automation unavailable in this environment | NOT RUN |

The live API smoke check used read-only requests; it did not submit or modify feedback. `npm run` lists only the app start and database setup scripts; no dedicated lint, unit-test, or build command is configured.


# Conclusion and Future Scope



The system connects a normalized MySQL database and its SQL lab artefacts to a role-protected local website. The website includes a workflow-oriented landing page, a student task completion visualization, threshold-protected faculty time-series and criterion charts with response-volume context, same-term course comparison, accessible chart tables, role-specific guided tours, assignment summaries, and filters based on authorized results. The trend snapshot is short because the deterministic seed contains only six qualifying dated responses; the app does not invent a longer history.

The project remains a local academic demonstration. Only one course currently meets the response threshold in the seeded term, so the course comparison contains one qualifying course until additional real demo feedback is collected. Coordinator/administrator reference maintenance supports creating/listing courses and assigning them to faculty and terms; editing/deleting reference records and account administration are not implemented. UI filters, CSV download, course-offering form, chart table/keyboard access, and guided tour have not been exercised in a browser, and responsive layouts, animation, and page appearance have not been visually inspected. No browser screenshots were captured; earlier Edge headless and Firefox attempts were blocked by local process/policy issues. The custom backend relies on local CLI invocation and SQL escaping rather than a pooled database driver. A full desktop/mobile browser rehearsal remains a follow-up.

# References



1. Student-provided, *Product Requirements Document: Student Feedback and Faculty Performance Analysis System*, version 1.0, workspace file `PRD.md`.
2. *2502051035_SohamPoddar_LabReport.pdf*, used as the academic report structure and cover-page reference.
3. *RDBMS project Report Format.docx* and *Lab Project(1).docx*: referenced in the assignment prompt; source files were not present in the workspace and were not available for inspection.
4. MySQL 8.0 server help/version output and local installed command-line tools were consulted; no external textbooks or online documentation were consulted.
5. Oracle dialect source is supplied as a compatibility implementation, but no Oracle software or Oracle documentation was used or available to execute/validate it in this environment.

# Database Source Code Appendix

The following listings are copied from the project SQL files. Their statement text and line breaks are included as maintained in the database scripts.

## backend/db/oracle/01_schema.sql

```sql
-- Oracle Database 21c XE / 23ai Free compatible schema.
-- Run as a dedicated schema owner in SQL Developer or SQL*Plus.
BEGIN EXECUTE IMMEDIATE
'DROP VIEW v_faculty_summary'
;
EXCEPTION
WHEN OTHERS
THEN
IF SQLCODE != - 942
THEN RAISE;
END
IF;
END;
/
BEGIN EXECUTE IMMEDIATE
'DROP VIEW v_assignment_summary'
;
EXCEPTION
WHEN OTHERS
THEN
IF SQLCODE != - 942
THEN RAISE;
END
IF;
END;
/
BEGIN
FOR t IN
(
  SELECT table_name
  FROM user_tables
  WHERE table_name IN
  (
    'FEEDBACK_AUDIT'
    ,
    'FEEDBACK_RATING'
    ,
    'FEEDBACK'
    ,
    'FACULTY_COURSE'
    ,
    'ACADEMIC_TERM'
    ,
    'COURSE'
    ,
    'FACULTY'
    ,
    'STUDENT'
    ,
    'USER_ACCOUNT'
    ,
    'APP_ROLE'
  )
)
LOOP EXECUTE IMMEDIATE
'DROP TABLE '
|| t.table_name ||
' CASCADE CONSTRAINTS PURGE'
;
END
LOOP;
END;
/
CREATE TABLE app_role
(
  role_id NUMBER
  (
    3
  )
  CONSTRAINT pk_app_role PRIMARY KEY,
  role_name VARCHAR2
  (
    20
  )
  CONSTRAINT uq_role_name UNIQUE NOT
  NULL
)
;
CREATE TABLE user_account
(
  user_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  role_id NUMBER
  (
    3
  )
  NOT NULL REFERENCES app_role
  (
    role_id
  )
  ,
  email VARCHAR2
  (
    120
  )
  NOT NULL UNIQUE,
  display_name VARCHAR2
  (
    100
  )
  NOT NULL,
  password_hash VARCHAR2
  (
    200
  )
  NOT NULL,
  active NUMBER
  (
    1
  )
  DEFAULT 1 NOT NULL
  CHECK
  (
    active IN
    (
      0,
      1
    )
  )
  ,
  created_at TIMESTAMP DEFAULT SYSTIMESTAMP
  NOT NULL
)
;
CREATE TABLE student
(
  student_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  user_id NUMBER NOT NULL
  UNIQUE REFERENCES user_account
  (
    user_id
  )
  ,
  student_code VARCHAR2
  (
    20
  )
  NOT NULL UNIQUE,
  program VARCHAR2
  (
    80
  )
  NOT NULL
)
;
CREATE TABLE faculty
(
  faculty_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  user_id NUMBER NOT NULL
  UNIQUE REFERENCES user_account
  (
    user_id
  )
  ,
  faculty_code VARCHAR2
  (
    20
  )
  NOT NULL UNIQUE,
  department VARCHAR2
  (
    80
  )
  NOT NULL
)
;
CREATE TABLE course
(
  course_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  course_code VARCHAR2
  (
    20
  )
  NOT NULL UNIQUE,
  title VARCHAR2
  (
    120
  )
  NOT NULL,
  department VARCHAR2
  (
    80
  )
  NOT NULL
)
;
CREATE TABLE academic_term
(
  term_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  term_name VARCHAR2
  (
    40
  )
  NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  feedback_opens DATE NOT NULL,
  feedback_closes DATE NOT NULL,
  CONSTRAINT ck_term_dates CHECK
  (
    starts_on < ends_on AND feedback_opens <=
    feedback_closes
  )
)
;
CREATE TABLE faculty_course
(
  assignment_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  faculty_id NUMBER NOT NULL
  REFERENCES faculty
  (
    faculty_id
  )
  ,
  course_id NUMBER NOT NULL
  REFERENCES course
  (
    course_id
  )
  ,
  term_id NUMBER NOT NULL
  REFERENCES academic_term
  (
    term_id
  )
  ,
  CONSTRAINT uq_faculty_course_term UNIQUE
  (
    faculty_id,
    course_id,
    term_id
  )
)
;
CREATE TABLE feedback
(
  feedback_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  student_id NUMBER NOT NULL
  REFERENCES student
  (
    student_id
  )
  ,
  assignment_id NUMBER NOT NULL
  REFERENCES faculty_course
  (
    assignment_id
  )
  ,
  comment_text VARCHAR2
  (
    500
  )
  ,
  submitted_at TIMESTAMP DEFAULT SYSTIMESTAMP
  NOT NULL,
  updated_at TIMESTAMP DEFAULT SYSTIMESTAMP
  NOT NULL,
  CONSTRAINT uq_feedback_submission UNIQUE
  (
    student_id,
    assignment_id
  )
)
;
CREATE TABLE feedback_rating
(
  feedback_id NUMBER NOT NULL
  REFERENCES feedback
  (
    feedback_id
  )
  ,
  criterion VARCHAR2
  (
    20
  )
  NOT NULL CHECK
  (
    criterion IN
    (
      'clarity'
      ,
      'engagement'
      ,
      'preparedness'
      ,
      'helpfulness'
    )
  )
  ,
  rating NUMBER
  (
    1
  )
  NOT NULL CHECK
  (
    rating BETWEEN 1 AND
    5
  )
  ,
  CONSTRAINT pk_feedback_rating PRIMARY KEY
  (
    feedback_id,
    criterion
  )
)
;
CREATE TABLE feedback_audit
(
  audit_id NUMBER GENERATED BY
  DEFAULT AS IDENTITY PRIMARY
  KEY,
  feedback_id NUMBER NOT NULL
  REFERENCES feedback
  (
    feedback_id
  )
  ,
  action_type VARCHAR2
  (
    10
  )
  NOT NULL CHECK
  (
    action_type IN
    (
      'INSERT'
      ,
      'UPDATE'
    )
  )
  ,
  changed_at TIMESTAMP DEFAULT SYSTIMESTAMP
  NOT NULL
)
;
CREATE INDEX ix_assignment_term_course
ON faculty_course
(
  term_id,
  course_id,
  faculty_id
)
;
CREATE INDEX ix_feedback_assignment
ON feedback
(
  assignment_id,
  submitted_at
)
;
CREATE VIEW v_assignment_summary AS
SELECT a.assignment_id, f.faculty_id, u.display_name
faculty, c.course_id, c.course_code, c.title
course, t.term_id, t.term_name, COUNT
(
  DISTINCT fb.feedback_id
)
response_count, ROUND
(
  AVG
  (
    fr.rating
  )
  ,
  2
)
overall_average
FROM faculty_course a
JOIN faculty f
ON f.faculty_id = a.faculty_id
JOIN user_account u
ON u.user_id = f.user_id
JOIN course c
ON c.course_id = a.course_id
JOIN academic_term t
ON t.term_id = a.term_id
LEFT
JOIN feedback fb
ON fb.assignment_id = a.assignment_id
LEFT
JOIN feedback_rating fr
ON fr.feedback_id = fb.feedback_id
GROUP BY a.assignment_id, f.faculty_id,
u.display_name, c.course_id, c.course_code, c.title,
t.term_id, t.term_name;
CREATE VIEW v_faculty_summary AS
SELECT faculty_id, faculty, SUM
(
  response_count
)
response_count, ROUND
(
  AVG
  (
    overall_average
  )
  ,
  2
)
overall_average
FROM v_assignment_summary
GROUP BY faculty_id, faculty;
```
## backend/db/oracle/02_seed.sql

```sql
INSERT INTO app_role
VALUES
(
  1,
  'Student'
)
;
INSERT INTO app_role
VALUES
(
  2,
  'Faculty'
)
;
INSERT INTO app_role
VALUES
(
  3,
  'Coordinator'
)
;
INSERT INTO app_role
VALUES
(
  4,
  'Administrator'
)
;
-- Fictional local-only accounts. Replace the marker hash with the application's generated hash if using this seed for a web integration.
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student@demo.local'
  ,
  'Aarav Sharma'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student2@demo.local'
  ,
  'Isha Patel'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  2,
  'faculty@demo.local'
  ,
  'Dr. Meera Rao'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  2,
  'faculty2@demo.local'
  ,
  'Prof. Kabir Sen'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  3,
  'coordinator@demo.local'
  ,
  'Nisha Verma'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  4,
  'admin@demo.local'
  ,
  'System Administrator'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student3@demo.local'
  ,
  'Rohan Das'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student4@demo.local'
  ,
  'Anaya Iyer'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student5@demo.local'
  ,
  'Dev Malhotra'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student6@demo.local'
  ,
  'Mira Bose'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO user_account
(
  role_id,
  email,
  display_name,
  password_hash
)
VALUES
(
  1,
  'student7@demo.local'
  ,
  'Kabir Jain'
  ,
  'DEMO_HASH_NOT_FOR_LOGIN'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  1,
  'S1001'
  ,
  'B.Tech CSE'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  2,
  'S1002'
  ,
  'B.Tech CSE'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  7,
  'S1003'
  ,
  'B.Tech CSE'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  8,
  'S1004'
  ,
  'B.Tech CSE'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  9,
  'S1005'
  ,
  'B.Tech CSE'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  10,
  'S1006'
  ,
  'B.Tech CSE'
)
;
INSERT INTO student
(
  user_id,
  student_code,
  program
)
VALUES
(
  11,
  'S1007'
  ,
  'B.Tech CSE'
)
;
INSERT INTO faculty
(
  user_id,
  faculty_code,
  department
)
VALUES
(
  3,
  'F100'
  ,
  'Computer Science'
)
;
INSERT INTO faculty
(
  user_id,
  faculty_code,
  department
)
VALUES
(
  4,
  'F101'
  ,
  'Computer Science'
)
;
INSERT INTO course
(
  course_code,
  title,
  department
)
VALUES
(
  'CSE201'
  ,
  'Database Systems'
  ,
  'Computer Science'
)
;
INSERT INTO course
(
  course_code,
  title,
  department
)
VALUES
(
  'CSE205'
  ,
  'Web Engineering'
  ,
  'Computer Science'
)
;
INSERT INTO academic_term
(
  term_name,
  starts_on,
  ends_on,
  feedback_opens,
  feedback_closes
)
VALUES
(
  'Fall 2026'
  ,
  DATE
  '2026-08-01'
  ,
  DATE
  '2026-12-20'
  ,
  DATE
  '2026-10-01'
  ,
  DATE
  '2026-11-30'
)
;
INSERT INTO faculty_course
(
  faculty_id,
  course_id,
  term_id
)
VALUES
(
  1,
  1,
  1
)
;
INSERT INTO faculty_course
(
  faculty_id,
  course_id,
  term_id
)
VALUES
(
  2,
  1,
  1
)
;
INSERT INTO faculty_course
(
  faculty_id,
  course_id,
  term_id
)
VALUES
(
  1,
  2,
  1
)
;
-- Seed historical rows are inserted by this setup script; the feedback-window trigger applies to subsequent inserts.
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  1,
  1,
  'Clear examples'
  ,
  TIMESTAMP
  '2026-10-05 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  2,
  1,
  'Helpful discussions'
  ,
  TIMESTAMP
  '2026-10-06 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  3,
  1,
  'Well structured'
  ,
  TIMESTAMP
  '2026-10-07 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  4,
  1,
  'Good pace'
  ,
  TIMESTAMP
  '2026-10-08 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  5,
  1,
  'Useful exercises'
  ,
  TIMESTAMP
  '2026-10-09 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  6,
  1,
  'More practice please'
  ,
  TIMESTAMP
  '2026-10-10 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  1,
  2,
  'Good course'
  ,
  TIMESTAMP
  '2026-10-11 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  2,
  2,
  'Clear lectures'
  ,
  TIMESTAMP
  '2026-10-12 12:00:00'
)
;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment_text,
  submitted_at
)
VALUES
(
  3,
  2,
  'Helpful feedback'
  ,
  TIMESTAMP
  '2026-10-13 12:00:00'
)
;
INSERT INTO feedback_rating
(
  feedback_id,
  criterion,
  rating
)
SELECT f.feedback_id, c.criterion,
CASE c.criterion
WHEN
'clarity'
THEN 4
WHEN
'engagement'
THEN 5
WHEN
'preparedness'
THEN 4
ELSE 5
END
FROM feedback f
CROSS
JOIN
(
  SELECT
  'clarity'
  criterion
  FROM dual
  UNION ALL
  SELECT
  'engagement'
  FROM dual
  UNION ALL
  SELECT
  'preparedness'
  FROM dual
  UNION ALL
  SELECT
  'helpfulness'
  FROM dual
)
c;
COMMIT;
```
## backend/db/oracle/03_programs.sql

```sql
CREATE OR REPLACE PROCEDURE
sp_assignment_summary
(
  p_assignment_id IN NUMBER
)
AS
BEGIN
FOR r IN
(
  SELECT criterion,
  COUNT
  (
    *
  )
  rating_count,
  ROUND
  (
    AVG
    (
      rating
    )
    ,
    2
  )
  average_rating
  FROM feedback_rating
  WHERE feedback_id IN
  (
    SELECT feedback_id
    FROM feedback
    WHERE assignment_id = p_assignment_id
  )
  GROUP BY criterion
  ORDER BY criterion
)
LOOP DBMS_OUTPUT.PUT_LINE
(
  r.criterion ||
  ': '
  || r.rating_count ||
  ' ratings, average='
  || r.average_rating
)
;
END
LOOP;
END;
/
CREATE OR REPLACE PROCEDURE
sp_course_summary
(
  p_course_id IN NUMBER,
  p_term_id IN NUMBER
)
AS v_responses NUMBER;
v_average NUMBER;
BEGIN
SELECT NVL
(
  SUM
  (
    response_count
  )
  ,
  0
)
, ROUND
(
  AVG
  (
    overall_average
  )
  ,
  2
)
INTO v_responses, v_average
FROM v_assignment_summary
WHERE course_id = p_course_id AND
term_id = p_term_id;
DBMS_OUTPUT.PUT_LINE
(
  'responses='
  || v_responses ||
  '; average='
  || NVL
  (
    TO_CHAR
    (
      v_average
    )
    ,
    'N/A'
  )
)
;
END;
/
CREATE OR REPLACE FUNCTION
fn_feedback_count
(
  p_assignment_id IN NUMBER
)
RETURN NUMBER AS v_count
NUMBER;
BEGIN
SELECT COUNT
(
  *
)
INTO v_count
FROM feedback
WHERE assignment_id = p_assignment_id;
RETURN v_count;
END;
/
CREATE OR REPLACE FUNCTION
fn_criterion_average
(
  p_assignment_id IN NUMBER,
  p_criterion IN VARCHAR2
)
RETURN NUMBER AS v_average
NUMBER;
BEGIN
SELECT ROUND
(
  AVG
  (
    r.rating
  )
  ,
  2
)
INTO v_average
FROM feedback_rating r
JOIN feedback f
ON f.feedback_id = r.feedback_id
WHERE f.assignment_id = p_assignment_id AND
r.criterion = p_criterion;
RETURN v_average;
END;
/
CREATE OR REPLACE TRIGGER
trg_feedback_audit_insert AFTER
INSERT
ON feedback
FOR
EACH ROW
BEGIN
INSERT INTO feedback_audit
(
  feedback_id,
  action_type
)
VALUES
(
  :NEW.feedback_id,
  'INSERT'
)
;
END;
/
CREATE OR REPLACE TRIGGER
trg_feedback_audit_update AFTER
UPDATE
ON feedback
FOR
EACH ROW
BEGIN :NEW.updated_at := SYSTIMESTAMP;
INSERT INTO feedback_audit
(
  feedback_id,
  action_type
)
VALUES
(
  :NEW.feedback_id,
  'UPDATE'
)
;
END;
/
CREATE OR REPLACE TRIGGER
trg_feedback_window BEFORE
INSERT
ON feedback
FOR
EACH ROW
DECLARE v_opens DATE;
v_closes DATE;
BEGIN
SELECT t.feedback_opens, t.feedback_closes INTO
v_opens, v_closes
FROM faculty_course a
JOIN academic_term t
ON t.term_id = a.term_id
WHERE a.assignment_id = :NEW.assignment_id;
IF TRUNC
(
  SYSDATE
)
NOT BETWEEN v_opens AND
v_closes
THEN RAISE_APPLICATION_ERROR
(
  - 20001,
  'Feedback window is closed'
)
;
END
IF;
EXCEPTION
WHEN NO_DATA_FOUND
THEN RAISE_APPLICATION_ERROR
(
  - 20002,
  'Unknown faculty-course assignment'
)
;
END;
/
```
## backend/db/oracle/04_demo.sql

```sql
SET SERVEROUTPUT
ON
PROMPT -- View output
SELECT *
FROM v_assignment_summary
ORDER BY assignment_id;
SELECT *
FROM v_faculty_summary
ORDER BY faculty_id;
PROMPT -- Stored procedures and functions
BEGIN sp_assignment_summary
(
  1
)
;
sp_course_summary
(
  1,
  1
)
;
DBMS_OUTPUT.PUT_LINE
(
  'count='
  || fn_feedback_count
  (
    1
  )
  ||
  '; clarity='
  || fn_criterion_average
  (
    1,
    'clarity'
  )
)
;
END;
/
PROMPT -- Explicit cursor program
DECLARE
CURSOR c IS
SELECT faculty, response_count, overall_average
FROM v_faculty_summary
ORDER BY faculty_id;
v c % ROWTYPE;
BEGIN
OPEN c;
LOOP
FETCH c INTO v;
EXIT
WHEN c % NOTFOUND;
DBMS_OUTPUT.PUT_LINE
(
  v.faculty ||
  ' | responses='
  || v.response_count ||
  ' | average='
  || v.overall_average
)
;
END
LOOP;
CLOSE c;
END;
/
PROMPT -- Trigger update proof
SELECT COUNT
(
  *
)
AS before_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment_text =
'Oracle trigger verification'
WHERE feedback_id = 1;
SELECT COUNT
(
  *
)
AS after_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment_text =
'Clear examples'
WHERE feedback_id = 1;
COMMIT;
PROMPT -- Index existence
SELECT index_name, table_name, column_name
FROM user_ind_columns
WHERE index_name IN
(
  'IX_ASSIGNMENT_TERM_COURSE'
  ,
  'IX_FEEDBACK_ASSIGNMENT'
)
ORDER BY index_name, column_position;
```
## backend/db/oracle/05_transactions_privileges.sql

```sql
-- Run in a disposable lab schema. Expected results are described by the comments; inspect row counts after each section.
SAVEPOINT before_demo;
INSERT INTO course
(
  course_code,
  title,
  department
)
VALUES
(
  'TMP900'
  ,
  'Temporary transaction row'
  ,
  'Computer Science'
)
;
COMMIT;
SELECT COUNT
(
  *
)
AS committed_count
FROM course
WHERE course_code =
'TMP900'
;
DELETE
FROM course
WHERE course_code =
'TMP900'
;
SAVEPOINT before_rollback;
INSERT INTO course
(
  course_code,
  title,
  department
)
VALUES
(
  'TMP901'
  ,
  'Rollback test row'
  ,
  'Computer Science'
)
;
ROLLBACK TO before_rollback;
SELECT COUNT
(
  *
)
AS rollback_count
FROM course
WHERE course_code =
'TMP901'
;
SAVEPOINT before_savepoint;
INSERT INTO course
(
  course_code,
  title,
  department
)
VALUES
(
  'TMP902'
  ,
  'Savepoint test row'
  ,
  'Computer Science'
)
;
SAVEPOINT after_insert;
UPDATE course SET title =
'Updated after savepoint'
WHERE course_code =
'TMP902'
;
ROLLBACK TO after_insert;
SELECT title
FROM course
WHERE course_code =
'TMP902'
;
ROLLBACK TO before_savepoint;
COMMIT;
-- Privileges: execute as schema owner after replacing the account name with a lab-created user.
-- CREATE USER feedback_reader IDENTIFIED BY "Use-A-Local-Password";
-- GRANT CREATE SESSION TO feedback_reader;
-- GRANT SELECT ON v_assignment_summary TO feedback_reader;
-- REVOKE SELECT ON v_assignment_summary FROM feedback_reader;
-- SELECT * FROM user_tab_privs_made WHERE grantee='FEEDBACK_READER';
```
## backend/db/oracle/06_queries.sql

```sql
-- Oracle SQL versions of the 17 retrieval queries (run after 01_schema.sql and 02_seed.sql).
-- 01 Inner joins: feedback with its student, faculty, course, and term.
SELECT s.student_code, c.course_code, u.display_name
faculty, t.term_name, fb.submitted_at
FROM feedback fb
JOIN student s
ON s.student_id = fb.student_id
JOIN faculty_course a
ON a.assignment_id = fb.assignment_id
JOIN faculty f
ON f.faculty_id = a.faculty_id
JOIN user_account u
ON u.user_id = f.user_id
JOIN course c
ON c.course_id = a.course_id
JOIN academic_term t
ON t.term_id = a.term_id
ORDER BY fb.feedback_id;
-- 02 Outer join: assignments with zero responses included.
SELECT a.assignment_id, c.course_code, u.display_name
faculty, COUNT
(
  fb.feedback_id
)
responses
FROM faculty_course a
JOIN course c
ON c.course_id = a.course_id
JOIN faculty f
ON f.faculty_id = a.faculty_id
JOIN user_account u
ON u.user_id = f.user_id
LEFT
JOIN feedback fb
ON fb.assignment_id = a.assignment_id
GROUP BY a.assignment_id, c.course_code,
u.display_name
ORDER BY a.assignment_id;
-- 03 Self join: faculty colleagues in the same department.
SELECT f1.faculty_code, f2.faculty_code, f1.department
FROM faculty f1
JOIN faculty f2
ON f1.department = f2.department AND
f1.faculty_id < f2.faculty_id;
-- 04 Aggregate feedback count and mean by faculty.
SELECT f.faculty_id, COUNT
(
  DISTINCT fb.feedback_id
)
responses, ROUND
(
  AVG
  (
    r.rating
  )
  ,
  2
)
avg_rating
FROM faculty f
JOIN faculty_course a
ON a.faculty_id = f.faculty_id
LEFT
JOIN feedback fb
ON fb.assignment_id = a.assignment_id
LEFT
JOIN feedback_rating r
ON r.feedback_id = fb.feedback_id
GROUP BY f.faculty_id;
-- 05 Course-level response count and averages.
SELECT c.course_code, c.title, COUNT
(
  DISTINCT fb.feedback_id
)
responses, ROUND
(
  AVG
  (
    r.rating
  )
  ,
  2
)
average
FROM course c
JOIN faculty_course a
ON a.course_id = c.course_id
LEFT
JOIN feedback fb
ON fb.assignment_id = a.assignment_id
LEFT
JOIN feedback_rating r
ON r.feedback_id = fb.feedback_id
GROUP BY c.course_code, c.title;
-- 06 Criterion averages per assignment.
SELECT a.assignment_id, r.criterion, COUNT
(
  *
)
ratings, ROUND
(
  AVG
  (
    r.rating
  )
  ,
  2
)
average
FROM faculty_course a
JOIN feedback fb
ON fb.assignment_id = a.assignment_id
JOIN feedback_rating r
ON r.feedback_id = fb.feedback_id
GROUP BY a.assignment_id, r.criterion;
-- 07 HAVING: only assignment groups that meet the analytics threshold.
SELECT assignment_id, faculty, course,
response_count
FROM v_assignment_summary
GROUP BY assignment_id, faculty,
course, response_count
HAVING response_count >= 5;
-- 08 Scalar subquery: feedback whose mean is above the overall criterion mean.
SELECT feedback_id, ROUND
(
  AVG
  (
    rating
  )
  ,
  2
)
average
FROM feedback_rating
GROUP BY feedback_id
HAVING AVG
(
  rating
)
>
(
  SELECT AVG
  (
    rating
  )
  FROM feedback_rating
)
;
-- 09 EXISTS: faculty with submitted responses.
SELECT faculty_code
FROM faculty f
WHERE EXISTS
(
  SELECT 1
  FROM faculty_course a
  JOIN feedback fb
  ON fb.assignment_id = a.assignment_id
  WHERE a.faculty_id = f.faculty_id
)
;
-- 10 NOT EXISTS: faculty without an assignment.
SELECT faculty_code
FROM faculty f
WHERE NOT EXISTS
(
  SELECT 1
  FROM faculty_course a
  WHERE a.faculty_id = f.faculty_id
)
;
-- 11 Set union: course ids in the assignment relation and courses with responses.
SELECT course_id
FROM faculty_course
UNION
SELECT a.course_id
FROM faculty_course a
JOIN feedback fb
ON fb.assignment_id = a.assignment_id;
-- 12 Set difference expressed with NOT EXISTS: assigned courses with no feedback.
SELECT c.course_code
FROM course c
WHERE NOT EXISTS
(
  SELECT 1
  FROM faculty_course a
  JOIN feedback fb
  ON fb.assignment_id = a.assignment_id
  WHERE a.course_id = c.course_id
)
;
-- 13 Most recent feedback, with optional comment fallback.
SELECT feedback_id, submitted_at, COALESCE
(
  comment_text,
  '(no comment)'
)
comment_text
FROM feedback
ORDER BY submitted_at DESC
FETCH FIRST 5 ROWS
ON LY;
-- 14 Term aggregates.
SELECT term_name, COUNT
(
  *
)
assignment_count, SUM
(
  response_count
)
responses, ROUND
(
  AVG
  (
    overall_average
  )
  ,
  2
)
mean
FROM v_assignment_summary
GROUP BY term_name;
-- 15 Rating distribution by criterion.
SELECT criterion, rating, COUNT
(
  *
)
rating_count
FROM feedback_rating
GROUP BY criterion, rating
ORDER BY criterion, rating;
-- 16 Anti-join: students with no response to assignment 3.
SELECT s.student_code
FROM student s
WHERE NOT EXISTS
(
  SELECT 1
  FROM feedback fb
  WHERE fb.student_id = s.student_id AND
  fb.assignment_id = 3
)
;
-- 17 View query: course and response summaries.
SELECT course_code, course, term_name,
response_count, overall_average
FROM v_assignment_summary
ORDER BY assignment_id;
```
## backend/db/privileges.sql

```sql
-- Run as an administrative MySQL account. The application connects with a local root account only for this isolated demo.
CREATE USER
IF NOT EXISTS'feedback_reader'@'localhost'
IDENTIFIED BY'DemoReader!26';
GRANT
SELECT
ON feedback_demo.v_assignment_summary TO 'feedback_reader'@'localhost';
SHOW GRANTS FOR 'feedback_reader'@'localhost';
REVOKE
SELECT
ON feedback_demo.v_assignment_summary
FROM 'feedback_reader'@'localhost';
SHOW GRANTS
FOR 'feedback_reader'@'localhost';
DROP USER
IF EXISTS 'feedback_reader'@'localhost';
```
## backend/db/programs.sql

```sql
USE feedback_demo;
DELIMITER $$
DROP PROCEDURE
IF EXISTS sp_cursor_faculty_summaries$$
CREATE PROCEDURE sp_cursor_faculty_summaries()
BEGIN
DECLARE done INT DEFAULT 0;
DECLARE nm VARCHAR(100);
DECLARE n INT;
DECLARE av DECIMAL(5,2);
DECLARE cur CURSOR FOR
SELECT faculty,
SUM(response_count),
ROUND(AVG(overall_average),2)
FROM v_assignment_summary
GROUP BY faculty;
DECLARE CONTINUE HANDLER
FOR NOT FOUND SET done = 1;
OPEN cur;
read_loop :
LOOP
FETCH cur INTO nm, n, av;
IF done = 1
THEN LEAVE read_loop;
END IF;
SELECT nm AS faculty_name,
n AS response_count, av
AS overall_average;
END LOOP;
CLOSE cur;
END$$
DELIMITER ;
-- Index metadata evidence.
SELECT index_name, table_name, column_name
FROM information_schema.statistics
WHERE table_schema =
'feedback_demo'
AND index_name IN('ix_assignment_term_course','ix_feedback_assignment')
ORDER BY index_name, seq_in_index;
-- View evidence.
SELECT *
FROM v_assignment_summary
ORDER BY assignment_id;
SELECT *
FROM v_faculty_summary
ORDER BY faculty_id;
-- Stored procedure/function invocation evidence.
CALL sp_assignment_summary(1);
CALL sp_course_summary(1,1);
SELECT fn_feedback_count(  1)
AS responses, fn_criterion_average(  1,'clarity')
AS clarity_average;
CALL sp_cursor_faculty_summaries();
-- Trigger check: updates add one audit row.
SELECT COUNT(*)
AS before_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment =
'Trigger verification'
WHERE feedback_id = 1;
SELECT COUNT(*)
AS after_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment =
'Clear examples'
WHERE feedback_id = 1;
```
## backend/db/queries.sql

```sql
USE feedback_demo;


-- Query 01: Student submissions with course, faculty, and term.
-- Uses inner joins.

SELECT
    s.student_code,
    c.course_code,
    u.display_name AS faculty,
    t.term_name,
    fb.submitted_at
FROM feedback AS fb
JOIN student AS s
    USING (student_id)
JOIN faculty_course AS a
    USING (assignment_id)
JOIN faculty AS f
    USING (faculty_id)
JOIN user_account AS u
    ON u.user_id = f.user_id
JOIN course AS c
    USING (course_id)
JOIN academic_term AS t
    USING (term_id)
ORDER BY fb.feedback_id;


-- Query 02: Include assignments with no responses.
-- Uses a left outer join.

SELECT
    a.assignment_id,
    c.course_code,
    u.display_name AS faculty,
    COUNT(fb.feedback_id) AS responses
FROM faculty_course AS a
JOIN course AS c
    USING (course_id)
JOIN faculty AS f
    USING (faculty_id)
JOIN user_account AS u
    USING (user_id)
LEFT JOIN feedback AS fb
    USING (assignment_id)
GROUP BY
    a.assignment_id,
    c.course_code,
    u.display_name
ORDER BY a.assignment_id;


-- Query 03: Faculty paired with colleagues.
-- Uses a self join within departments.

SELECT
    f1.faculty_code,
    f2.faculty_code,
    f1.department
FROM faculty AS f1
JOIN faculty AS f2
    ON f1.department = f2.department
    AND f1.faculty_id < f2.faculty_id;


-- Query 04: Faculty response counts and mean ratings.

SELECT
    f.faculty_code,
    COUNT(DISTINCT fb.feedback_id) AS responses,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM faculty AS f
JOIN faculty_course AS a
    USING (faculty_id)
LEFT JOIN feedback AS fb
    USING (assignment_id)
LEFT JOIN feedback_rating AS r
    USING (feedback_id)
GROUP BY f.faculty_code;


-- Query 05: Course-level response counts and averages.

SELECT
    c.course_code,
    c.title,
    COUNT(DISTINCT fb.feedback_id) AS responses,
    ROUND(AVG(r.rating), 2) AS average
FROM course AS c
JOIN faculty_course AS a
    USING (course_id)
LEFT JOIN feedback AS fb
    USING (assignment_id)
LEFT JOIN feedback_rating AS r
    USING (feedback_id)
GROUP BY
    c.course_code,
    c.title;


-- Query 06: Criterion averages by assignment.

SELECT
    a.assignment_id,
    r.criterion,
    COUNT(*) AS ratings,
    ROUND(AVG(r.rating), 2) AS average
FROM faculty_course AS a
JOIN feedback AS fb
    USING (assignment_id)
JOIN feedback_rating AS r
    USING (feedback_id)
GROUP BY
    a.assignment_id,
    r.criterion;


-- Query 07: Assignments with at least five responses.
-- Uses HAVING.

SELECT
    assignment_id,
    faculty,
    course,
    response_count
FROM v_assignment_summary
GROUP BY
    assignment_id,
    faculty,
    course,
    response_count
HAVING response_count >= 5;


-- Query 08: Feedback above the overall rating mean.
-- Uses a scalar subquery.

SELECT
    feedback_id,
    ROUND(AVG(rating), 2) AS average
FROM feedback_rating
GROUP BY feedback_id
HAVING AVG(rating) > (
    SELECT AVG(rating)
    FROM feedback_rating
);


-- Query 09: Faculty with responses.
-- Uses EXISTS.

SELECT faculty_code
FROM faculty AS f
WHERE EXISTS (
    SELECT 1
    FROM faculty_course AS a
    JOIN feedback AS fb
        USING (assignment_id)
    WHERE a.faculty_id = f.faculty_id
);


-- Query 10: Faculty without assignments.
-- Uses NOT EXISTS.

SELECT faculty_code
FROM faculty AS f
WHERE NOT EXISTS (
    SELECT 1
    FROM faculty_course AS a
    WHERE a.faculty_id = f.faculty_id
);


-- Query 11: Union of assigned courses and courses with responses.

SELECT course_id
FROM faculty_course

UNION

SELECT a.course_id
FROM faculty_course AS a
JOIN feedback AS fb
    USING (assignment_id);


-- Query 12: Assigned courses without feedback.
-- Uses set difference logic.

SELECT c.course_code
FROM course AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM faculty_course AS a
    JOIN feedback AS fb
        USING (assignment_id)
    WHERE a.course_id = c.course_id
);


-- Query 13: Five most recent responses with optional comments.

SELECT
    feedback_id,
    submitted_at,
    COALESCE(comment, '(no comment)') AS comment
FROM feedback
ORDER BY submitted_at DESC
LIMIT 5;


-- Query 14: Term-level summaries across faculty and courses.

SELECT
    term_name,
    COUNT(*) AS assignment_count,
    SUM(response_count) AS responses,
    ROUND(AVG(overall_average), 2) AS mean
FROM v_assignment_summary
GROUP BY term_name;


-- Query 15: Rating distribution by criterion.

SELECT
    criterion,
    rating,
    COUNT(*) AS rating_count
FROM feedback_rating
GROUP BY
    criterion,
    rating
ORDER BY
    criterion,
    rating;


-- Query 16: Students who have not responded to assignment 3.
-- Uses an anti-join.

SELECT s.student_code
FROM student AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM feedback AS fb
    WHERE fb.student_id = s.student_id
      AND fb.assignment_id = 3
);


-- Query 17: Course and response summaries using a view.

SELECT
    course_code,
    course,
    term_name,
    response_count,
    overall_average
FROM v_assignment_summary
ORDER BY assignment_id;
```
## backend/db/schema.sql

```sql
CREATE DATABASE IF NOT EXISTS feedback_demo
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE feedback_demo;

SET FOREIGN_KEY_CHECKS = 0;

DROP VIEW IF EXISTS v_faculty_summary;
DROP VIEW IF EXISTS v_assignment_summary;

DROP TABLE IF EXISTS
    feedback_audit,
    feedback_rating,
    feedback,
    faculty_course,
    academic_term,
    course,
    faculty,
    student,
    user_account,
    app_role;

SET FOREIGN_KEY_CHECKS = 1;


-- 1. Role and user tables

CREATE TABLE app_role (
    role_id TINYINT PRIMARY KEY,
    role_name VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE user_account (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    role_id TINYINT NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    password_hash VARCHAR(200) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (role_id)
        REFERENCES app_role(role_id)
        ON DELETE RESTRICT
);


-- 2. Student, faculty and course tables

CREATE TABLE student (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    student_code VARCHAR(20) UNIQUE NOT NULL,
    program VARCHAR(80) NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
        ON DELETE RESTRICT
);

CREATE TABLE faculty (
    faculty_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    faculty_code VARCHAR(20) UNIQUE NOT NULL,
    department VARCHAR(80) NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
        ON DELETE RESTRICT
);

CREATE TABLE course (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(120) NOT NULL,
    department VARCHAR(80) NOT NULL
);


-- 3. Academic term and faculty assignments

CREATE TABLE academic_term (
    term_id INT AUTO_INCREMENT PRIMARY KEY,
    term_name VARCHAR(40) NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    feedback_opens DATE NOT NULL,
    feedback_closes DATE NOT NULL,

    CHECK (starts_on < ends_on),
    CHECK (feedback_opens <= feedback_closes)
);

CREATE TABLE faculty_course (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NOT NULL,
    course_id INT NOT NULL,
    term_id INT NOT NULL,

    UNIQUE (faculty_id, course_id, term_id),

    FOREIGN KEY (faculty_id)
        REFERENCES faculty(faculty_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (course_id)
        REFERENCES course(course_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (term_id)
        REFERENCES academic_term(term_id)
        ON DELETE RESTRICT
);


-- 4. Feedback, ratings and audit tables

CREATE TABLE feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    assignment_id INT NOT NULL,
    comment VARCHAR(500),
    submitted_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    UNIQUE (student_id, assignment_id),

    FOREIGN KEY (student_id)
        REFERENCES student(student_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (assignment_id)
        REFERENCES faculty_course(assignment_id)
        ON DELETE RESTRICT
);

CREATE TABLE feedback_rating (
    feedback_id INT NOT NULL,

    criterion ENUM(
        'clarity',
        'engagement',
        'preparedness',
        'helpfulness'
    ) NOT NULL,

    rating TINYINT NOT NULL
        CHECK (rating BETWEEN 1 AND 5),

    PRIMARY KEY (feedback_id, criterion),

    FOREIGN KEY (feedback_id)
        REFERENCES feedback(feedback_id)
        ON DELETE RESTRICT
);

CREATE TABLE feedback_audit (
    audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    feedback_id INT NOT NULL,

    action_type ENUM(
        'INSERT',
        'UPDATE'
    ) NOT NULL,

    changed_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);


-- 5. Indexes

CREATE INDEX ix_assignment_term_course
    ON faculty_course (
        term_id,
        course_id,
        faculty_id
    );

CREATE INDEX ix_feedback_assignment
    ON feedback (
        assignment_id,
        submitted_at
    );


-- 6. Assignment summary view

CREATE VIEW v_assignment_summary AS
SELECT
    a.assignment_id,
    f.faculty_id,
    u.display_name AS faculty,
    c.course_id,
    c.course_code,
    c.title AS course,
    t.term_id,
    t.term_name,
    COUNT(DISTINCT fb.feedback_id) AS response_count,
    ROUND(AVG(fr.rating), 2) AS overall_average

FROM faculty_course AS a

JOIN faculty AS f
    ON f.faculty_id = a.faculty_id

JOIN user_account AS u
    ON u.user_id = f.user_id

JOIN course AS c
    ON c.course_id = a.course_id

JOIN academic_term AS t
    ON t.term_id = a.term_id

LEFT JOIN feedback AS fb
    ON fb.assignment_id = a.assignment_id

LEFT JOIN feedback_rating AS fr
    ON fr.feedback_id = fb.feedback_id

GROUP BY
    a.assignment_id,
    f.faculty_id,
    u.display_name,
    c.course_id,
    c.course_code,
    c.title,
    t.term_id,
    t.term_name;


-- 7. Faculty summary view

CREATE VIEW v_faculty_summary AS
SELECT
    faculty_id,
    faculty,
    SUM(response_count) AS response_count,
    ROUND(AVG(overall_average), 2) AS overall_average

FROM v_assignment_summary

GROUP BY
    faculty_id,
    faculty;


-- 8. Remove existing triggers and routines

DROP TRIGGER IF EXISTS trg_feedback_audit_insert;
DROP TRIGGER IF EXISTS trg_feedback_audit_update;
DROP TRIGGER IF EXISTS trg_feedback_date_insert;

DROP PROCEDURE IF EXISTS sp_assignment_summary;
DROP PROCEDURE IF EXISTS sp_course_summary;

DROP FUNCTION IF EXISTS fn_feedback_count;
DROP FUNCTION IF EXISTS fn_criterion_average;


-- 9. Feedback audit triggers

DELIMITER $$

CREATE TRIGGER trg_feedback_audit_insert
AFTER INSERT ON feedback
FOR EACH ROW
BEGIN
    INSERT INTO feedback_audit (
        feedback_id,
        action_type
    )
    VALUES (
        NEW.feedback_id,
        'INSERT'
    );
END$$


CREATE TRIGGER trg_feedback_audit_update
AFTER UPDATE ON feedback
FOR EACH ROW
BEGIN
    INSERT INTO feedback_audit (
        feedback_id,
        action_type
    )
    VALUES (
        NEW.feedback_id,
        'UPDATE'
    );
END$$


-- 10. Feedback submission date validation

CREATE TRIGGER trg_feedback_date_insert
BEFORE INSERT ON feedback
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM faculty_course AS a

        JOIN academic_term AS t
            ON t.term_id = a.term_id

        WHERE a.assignment_id = NEW.assignment_id
          AND CURDATE()
              BETWEEN t.feedback_opens
              AND t.feedback_closes
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback window is closed';
    END IF;
END$$


-- 11. Assignment summary procedure

CREATE PROCEDURE sp_assignment_summary (
    IN p_assignment INT
)
BEGIN
    SELECT
        criterion,
        COUNT(*) AS rating_count,
        ROUND(AVG(rating), 2) AS average_rating

    FROM feedback_rating AS r

    JOIN feedback AS f
        ON f.feedback_id = r.feedback_id

    WHERE f.assignment_id = p_assignment

    GROUP BY criterion
    ORDER BY criterion;
END$$


-- 12. Course summary procedure

CREATE PROCEDURE sp_course_summary (
    IN p_course INT,
    IN p_term INT
)
BEGIN
    SELECT
        course_code,
        course,
        term_name,
        SUM(response_count) AS response_count,
        ROUND(AVG(overall_average), 2) AS overall_average

    FROM v_assignment_summary

    WHERE course_id = p_course
      AND term_id = p_term

    GROUP BY
        course_code,
        course,
        term_name;
END$$


-- 13. Feedback count function

CREATE FUNCTION fn_feedback_count (
    p_assignment INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE n INT;

    SELECT COUNT(*)
    INTO n
    FROM feedback
    WHERE assignment_id = p_assignment;

    RETURN n;
END$$


-- 14. Criterion average function

CREATE FUNCTION fn_criterion_average (
    p_assignment INT,
    p_criterion VARCHAR(20)
)
RETURNS DECIMAL(5, 2)
READS SQL DATA
BEGIN
    DECLARE v DECIMAL(5, 2);

    SELECT ROUND(AVG(r.rating), 2)
    INTO v

    FROM feedback_rating AS r

    JOIN feedback AS f
        ON f.feedback_id = r.feedback_id

    WHERE f.assignment_id = p_assignment
      AND r.criterion = p_criterion;

    RETURN v;
END$$

DELIMITER ;
```
## backend/db/seed.sql

```sql
USE feedback_demo;

SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE feedback_audit;
TRUNCATE TABLE feedback_rating;
TRUNCATE TABLE feedback;
TRUNCATE TABLE faculty_course;
TRUNCATE TABLE academic_term;
TRUNCATE TABLE course;
TRUNCATE TABLE faculty;
TRUNCATE TABLE student;
TRUNCATE TABLE user_account;

DELETE FROM app_role;

SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO app_role
VALUES
    (1, 'Student'),
    (2, 'Faculty'),
    (3, 'Coordinator'),
    (4, 'Administrator');

-- Passwords use scrypt hashes generated by the
-- app seed utility.

INSERT INTO user_account (
    user_id,
    role_id,
    email,
    display_name,
    password_hash
)
VALUES
    (1, 1, 'student@demo.local', 'Aarav Sharma',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (2, 1, 'student2@demo.local', 'Isha Patel',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (3, 2, 'faculty@demo.local', 'Dr. Meera Rao',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (4, 2, 'faculty2@demo.local', 'Prof. Kabir Sen',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (5, 3, 'coordinator@demo.local', 'Nisha Verma',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (6, 4, 'admin@demo.local', 'System Administrator',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (7, 1, 'student3@demo.local', 'Rohan Das',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (8, 1, 'student4@demo.local', 'Anaya Iyer',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (9, 1, 'student5@demo.local', 'Dev Malhotra',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (10, 1, 'student6@demo.local', 'Mira Bose',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964'),
    (11, 1, 'student7@demo.local', 'Kabir Jain',
     '1275ca8a3b4d86a52e230c686244035e:564f2b02d5e0d6758ef4c062dc62b4fc8383fe81dc6f7137fa546ecd4f405b35e9083925974a7f4f14bf321e6b254f522e9e0584f7200bbd6e283b1c554f8964');

INSERT INTO student (
    user_id,
    student_code,
    program
)
VALUES
    (1, 'S1001', 'B.Tech CSE'),
    (2, 'S1002', 'B.Tech CSE'),
    (7, 'S1003', 'B.Tech CSE'),
    (8, 'S1004', 'B.Tech CSE'),
    (9, 'S1005', 'B.Tech CSE'),
    (10, 'S1006', 'B.Tech CSE'),
    (11, 'S1007', 'B.Tech CSE');

INSERT INTO faculty (
    user_id,
    faculty_code,
    department
)
VALUES
    (3, 'F100', 'Computer Science'),
    (4, 'F101', 'Computer Science');

INSERT INTO course (
    course_code,
    title,
    department
)
VALUES
    ('CSE201', 'Database Systems', 'Computer Science'),
    ('CSE205', 'Web Engineering', 'Computer Science');

INSERT INTO academic_term (
    term_name,
    starts_on,
    ends_on,
    feedback_opens,
    feedback_closes
)
VALUES
    ('Fall 2026', '2026-08-01', '2026-12-20',
     '2026-10-01', '2026-11-30');

INSERT INTO faculty_course (
    faculty_id,
    course_id,
    term_id
)
VALUES
    (1, 1, 1),
    (2, 1, 1),
    (1, 2, 1);

-- Seed feedback uses the same unique student/assignment key
-- as the live workflow.

INSERT INTO feedback (
    feedback_id,
    student_id,
    assignment_id,
    comment,
    submitted_at
)
VALUES
    (1, 1, 1, 'Clear examples', '2026-10-05'),
    (2, 2, 1, 'Helpful discussions', '2026-10-06'),
    (3, 3, 1, 'Well structured', '2026-10-07'),
    (4, 4, 1, 'Good pace', '2026-10-08'),
    (5, 5, 1, 'Useful exercises', '2026-10-09'),
    (6, 6, 1, 'More practice please', '2026-10-10'),
    (7, 1, 2, 'Good course', '2026-10-11'),
    (8, 2, 2, 'Clear lectures', '2026-10-12'),
    (9, 3, 2, 'Helpful feedback', '2026-10-13');

INSERT INTO feedback_rating (
    feedback_id,
    criterion,
    rating
)
SELECT
    fb.feedback_id,
    x.criterion,
    CASE x.criterion
        WHEN 'clarity' THEN 4
        WHEN 'engagement' THEN 5
        WHEN 'preparedness' THEN 4
        WHEN 'helpfulness' THEN 5
    END
FROM feedback AS fb
CROSS JOIN (
    SELECT 'clarity' AS criterion
    UNION ALL
    SELECT 'engagement'
    UNION ALL
    SELECT 'preparedness'
    UNION ALL
    SELECT 'helpfulness'
) AS x;
```
## backend/db/transactions.sql

```sql
USE feedback_demo;

-- Run each block separately in a session.
-- The final committed transaction is intentionally isolated.

-- ROLLBACK check: restore original term label.
START TRANSACTION;

UPDATE academic_term
SET term_name = 'Temporary rollback'
WHERE term_id = 1;

SELECT term_name
FROM academic_term
WHERE term_id = 1;

ROLLBACK;

SELECT term_name
FROM academic_term
WHERE term_id = 1;


-- SAVEPOINT check.
START TRANSACTION;

UPDATE course
SET title = 'Temporary title'
WHERE course_id = 1;

SAVEPOINT before_second_change;

UPDATE course
SET title = 'Discard this title'
WHERE course_id = 1;

ROLLBACK TO SAVEPOINT before_second_change;

SELECT title
FROM course
WHERE course_id = 1;

ROLLBACK;


-- COMMIT check using a disposable row.
-- Inspect the committed result, then remove it during reset.

DELETE FROM course
WHERE course_code = 'DEMO-COMMIT';

START TRANSACTION;

INSERT INTO course (
    course_code,
    title,
    department
)
VALUES (
    'DEMO-COMMIT',
    'Commit demonstration',
    'Computer Science'
);

COMMIT;

SELECT course_code, title
FROM course
WHERE course_code = 'DEMO-COMMIT';
```
