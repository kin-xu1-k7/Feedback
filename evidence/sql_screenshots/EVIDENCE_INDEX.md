# SQL Screenshot Evidence Index

No screenshots were captured in this run. The available execution environment provides command execution but no desktop screenshot/capture interface, and recreating terminal images from output would not be genuine screenshots. No PNG files are present. Genuine MySQL command output was saved separately under `evidence/` and is listed below as execution evidence, not as screenshots.

| Screenshot | Requirements Demonstrated | Evidence Summary | Status |
|---|---|---|---|
| 01_DDL_DML.png (not created) | Heading A — CREATE TABLE, PK/CHECK constraints, INSERT, UPDATE, DELETE | Session-scoped temporary table run; actual DDL/DML output: `../ddl-dml-actual.txt`. Screenshot missing. | NOT RUN |
| 02_SQL_Queries_Part1.png (not created) | Heading B — Queries 01–06; joins, aggregates, GROUP BY | Project query script contains 18 distinct SELECTs; all executed against MySQL 8.0.46; actual output: `../queries-actual.txt`. Screenshot missing. | NOT RUN |
| 03_SQL_Queries_Part2.png (not created) | Heading B — Queries 07–18; HAVING, subqueries, UNION/set-difference logic, GROUP BY | Same actual execution output file; screenshot missing. | NOT RUN |
| 04_Views_Indexes.png (not created) | Heading C — 2 views and 2 indexes | Both views selected; both indexes verified through `information_schema.statistics`; actual output: `../advanced-actual.txt`. Screenshot missing. | NOT RUN |
| 05_Procedures_Functions_Cursor.png (not created) | Heading C — 2 procedures, 2 functions, cursor | Two procedures and cursor procedure called; two functions returned values; actual output: `../advanced-actual.txt`. Screenshot missing. | NOT RUN |
| 06_Triggers.png (not created) | Heading C — 2 triggers minimum | Three trigger definitions retrieved with `SHOW CREATE TRIGGER`; behavior was not re-exercised in this run to avoid writing audit rows. Screenshot missing. | NOT RUN |
| 07_Transactions_Security.png (not created) | Heading D — COMMIT, ROLLBACK, SAVEPOINT, GRANT, verification, REVOKE, verification | Transactions executed on a temporary table; dedicated local reader user created, granted, verified, revoked, verified, then dropped. Outputs: `../transactions-actual.txt`, `../security-actual.txt`. Screenshot missing. | NOT RUN |
| 08_NoSQL_Sample.png (not created) | Heading E — NoSQL use case and sample document | Illustrative JSON only; no NoSQL database is implemented or tested. See `NoSQL_Illustrative_Sample.json`. Screenshot missing. | ILLUSTRATIVE |

## Coverage and gaps

- **Database implementation:** DDL/DML executed against a temporary table; screenshots not captured.
- **SQL queries:** 18 distinct project retrieval queries executed, covering joins, aggregates, GROUP BY, HAVING, subqueries and set operations; screenshots not captured.
- **Advanced features:** both views, two indexes, two procedures, two functions and cursor were executed/verified; trigger definitions verified. Trigger behavior was not re-run to avoid persistent audit changes; screenshots not captured.
- **Transactions and security:** all required transaction controls and a temporary user's GRANT/REVOKE lifecycle were executed and verified; screenshots not captured.
- **NoSQL:** illustrative JSON only; not a database implementation.

MySQL connection used the project-local server at `127.0.0.1:3307`, database `feedback_demo`. The standard MySQL80 service on port 3306 rejected passwordless root access. No project seed/reset scripts were run. The local MySQL server was started against the existing `data/mysql` directory; no project rows were intentionally modified. The initial startup attempt with an incorrectly quoted basedir failed before server startup.
