# Student Feedback and Faculty Performance Analysis System
## RDBMS Lab SQL Evidence Report

**Institution:** Manipal University Jaipur
**Database:** `feedback_demo`
**Engine:** MySQL 8.0.46
**Evidence status:** SQL execution logs are genuine. Screenshot capture was unavailable; no screenshot images are included.

# Certificate

This report organizes SQL execution evidence gathered from the existing project. Database setup and seed scripts were not run. Project database row counts were checked before and after the demonstration and remained unchanged. DDL/DML demonstrations used session-scoped temporary tables.

## Environment and safety

- Project-local MySQL was started on `127.0.0.1:3307` using the existing `data/mysql` directory.
- Selected schema: `feedback_demo`.
- Before and after counts: 11 feedback rows, 44 rating rows, 3 courses, and 29 audit rows.
- No seed/reset or schema recreation scripts were run. The temporary privilege account was dropped after verification.

## A. Database implementation — DDL and DML

A temporary table with a primary key and CHECK constraint was created. INSERT, UPDATE, and DELETE operations were executed and the row state/affected counts inspected. See `../ddl-dml-actual.txt` for the full client output.

## B. SQL queries and outputs

The project query script contains and executed 18 distinct retrieval queries. Coverage includes inner, outer, and self joins; aggregate functions; `GROUP BY`; `HAVING`; scalar and correlated subqueries; `EXISTS`/`NOT EXISTS`; `UNION`; and set-difference logic. See `../queries-actual.txt` for each executed statement and its actual MySQL output.

## C. Advanced database features

- Two views selected with results: `v_assignment_summary`, `v_faculty_summary`.
- Two indexes verified from `information_schema.statistics`.
- Procedures called: `sp_assignment_summary`, `sp_course_summary`.
- Functions called: `fn_feedback_count`, `fn_criterion_average`.
- Cursor procedure called: `sp_cursor_faculty_summaries`.
- Three trigger definitions inspected with `SHOW CREATE TRIGGER`. Trigger behavior was not re-exercised in this pass to avoid persistent audit rows.
- Full output: `../advanced-actual.txt`.

## D. Transaction management and security

`START TRANSACTION`, changes, `SAVEPOINT`, `ROLLBACK TO SAVEPOINT`, `ROLLBACK`, and `COMMIT` were demonstrated on a temporary table. A temporary local user received SELECT on the summary view; `SHOW GRANTS` verified the grant, then the privilege was revoked and verified absent. The user was dropped. See `../transactions-actual.txt` and `../security-actual.txt`.

## E. NoSQL component

An illustrative JSON example is included as `NoSQL_Illustrative_Sample.json`. It is not persisted in or connected to a NoSQL database. No NoSQL implementation is claimed.

## Screenshot evidence limitation

No PNG screenshots were captured because the execution environment provides no desktop screenshot interface. The folder `evidence/sql_screenshots/` therefore contains this report, the evidence index, and illustrative JSON only. SQL text logs are genuine client output but are not screenshots.

## Evidence index

| Screenshot | Requirement | Evidence / Status |
|---|---|---|
| 01_DDL_DML.png | DDL, constraints, INSERT, UPDATE, DELETE | Not captured; genuine output in `../ddl-dml-actual.txt` — NOT RUN |
| 02–03_SQL_Queries.png | 18 retrieval queries and required SQL concepts | Not captured; genuine output in `../queries-actual.txt` — NOT RUN |
| 04–06_Advanced.png | Views, indexes, procedures, functions, cursor, triggers | Not captured; genuine output in `../advanced-actual.txt` — NOT RUN |
| 07_Transactions_Security.png | Transaction controls and privilege lifecycle | Not captured; genuine output in `../transactions-actual.txt`, `../security-actual.txt` — NOT RUN |
| 08_NoSQL_Sample.png | Illustrative document | No screenshot; JSON only — ILLUSTRATIVE |

## Captured execution excerpt — transaction results

The values below are copied from actual MySQL client output in `../transactions-actual.txt`:

```text
| before_savepoint_rollback |
| after_savepoint_rollback |
| after_full_rollback |
```

For complete statements, result rows, object definitions, and command output, consult the text evidence files in the project `evidence/` folder.
