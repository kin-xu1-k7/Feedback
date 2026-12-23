# Isolated MySQL SQL Run

The canonical MySQL scripts were executed in an isolated schema named `feedback_demo_lab` on the project-local MySQL 8.0 server at `127.0.0.1:3307`. The working `feedback_demo` schema was not reset or written.

| Order | Script | Status | Notes |
|---|---|---|---|
| 1 | `01_schema_isolated.sql` | PASS | Schema/database name rewritten to the isolated `feedback_demo_lab`; creates ten tables and stored objects. |
| 2 | `02_seed_isolated.sql` | PASS | Seeded only the isolated schema. |
| 3 | `03_programs_isolated.sql` | PASS | Created cursor procedure, ran views/index/routine checks, and executed feedback audit UPDATE/restore inside the clone. |
| 4 | `04_queries_isolated.sql` | PASS | 18 read-only query statements executed; output retained. |
| 5 | `05_transactions_isolated.sql` | PASS | ROLLBACK, SAVEPOINT, and committed `DEMO-COMMIT` example ran in the clone. |
| 6 | `backend/db/privileges.sql` with isolated schema and unique account substitutions | PASS | Executed in memory; verified GRANT/REVOKE and dropped the temporary account. `06_privileges_display_redacted.sql` is a non-executable display copy with the password redacted. |

`07_final_verification.txt` confirms the working `feedback_demo` remains at 11 feedback rows, 44 ratings, 3 courses, and 29 audit rows. The isolated `feedback_demo_lab` has 10 tables, 9 feedback rows, 36 ratings, 3 courses, 11 audit rows, and one committed `DEMO-COMMIT` course. The temporary SQL account is absent. The clone remains available for review. Oracle scripts were not run; they require an Oracle database and are not MySQL SQL. Seed output was captured without verbose SQL echo so the user password hashes are not copied into the log.

## Connection for a screenshot

Connect MySQL Workbench or the MySQL CLI to host `127.0.0.1`, port `3307`, user `root`, database `feedback_demo_lab` (local demo root has no password in this project setup). Keep the screenshot on the isolated lab schema.

## To display the actual MySQL output

Open PowerShell and run a command such as:

```powershell
Get-Content evidence\sql_run_demo\04_queries_isolated.sql -Raw | & 'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe' --host=127.0.0.1 --port=3307 --user=root --batch --raw --table --verbose feedback_demo_lab
```

Use the corresponding `*_isolated.sql` files for DDL/seed/programs/transactions. For privileges, the generated password was intentionally not saved; use the captured `06_privileges_output.txt` or rerun with a newly generated password in a disposable setup.
