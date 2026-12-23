# Acceptance checklist (2026-10-20)

Status reflects work executed in this workspace. PASS is supported by a script or recorded output. PARTIAL means some required workflow exists but not the full criterion. NOT RUN is not a pass.

| Requirement | Status | Evidence / note |
|---|---|---|
| Read PRD fully | PASS | `PRD.md` reviewed through section 18. |
| Inspect original template and lab assignment | PARTIAL | Requested files absent; report uses supplied sequence description and placeholders. |
| Inspect repository/git | PASS | Workspace initially held only PRD; no git repository. |
| DB platform decision | PASS | MySQL 8.0.46 remains the verified website database. A separate Oracle-compatible source set was added; Oracle engine/SQL Developer are absent, so Oracle execution is NOT RUN. |
| Responsive three-layer real website | PARTIAL | HTML/CSS/JS + Node API + live MySQL CLI backend; responsive CSS authored, but browser viewport review NOT RUN. |
| Landing page | PASS | `frontend/public/index.html`; HTTP response checked. |
| Seeded sign in/password hashing | PASS | All four roles signed in; scrypt password hashes. Wrong-password and inactive-account attempts returned 401. |
| Logout | PASS | Logout returned success; the next protected task request returned 401. |
| Server role checks | PARTIAL | Student analytics denied 403; faculty data scoped to own profile. Admin/coordinator paths exercised partially. |
| Student dashboard/task status | PASS | Student login/task API returned three assignments, two existing and one unsubmitted after reset. |
| Four criterion form, client/server validation | PASS | Four ratings submitted; out-of-range rating returned HTTP 400. |
| Submission/edit confirmation | PASS | Live submit returned confirmation; second post updated existing response. |
| Duplicate prevention app and DB | PASS | Existing pair took update route; schema unique `(student_id,assignment_id)`. Constraint duplicate direct insert NOT separately attempted. |
| Atomic submission | PASS | Single MySQL CLI connection transaction committed feedback plus four ratings; observed four rating rows. |
| Window / eligibility enforcement | PASS | Open-window tasks listed; closed-window API insert returned HTTP 400 and MySQL trigger returned SQLSTATE 45000. |
| Faculty real analytics and count/averages | PASS | API matched MySQL view; six response group showed mean 4.50. |
| Threshold below five suppression | PASS | Faculty2 API returned three, `average:null`, suppressed true. |
| Coordinator/admin reference-data operations | PARTIAL | Course creation form/API and course-list display implemented; no update/delete or account management; creation and list tested via coordinator. |
| Faculty/course/term report filtering | PARTIAL | Coordinator analytics route applies numeric faculty/course/term filters; one course+term filter tested. UI filter selector unavailable. |
| Cumulative performance history and response volume | PASS | Authorized analytics API returned two real, threshold-qualified points (5 responses/4.00, then 6/4.08); below-threshold assignments returned no history. Evidence: `evidence/performance-trend.json`. |
| Criterion-specific time series | PASS | Same two API trend points returned cumulative averages for all four criteria. |
| Same-term course comparison | PARTIAL | UI compares qualifying assignments within a selected term. Only one course qualifies in the current seed, so a cross-course visual comparison is not currently possible. |
| Accessible chart data tables and keyboard targets | PARTIAL | Native expandable tables and focusable SVG markers are implemented; browser/assistive-technology verification NOT RUN. |
| Role-specific guided walkthrough | PARTIAL | Student/faculty/coordinator/admin tour sequences implemented against actual dashboard sections; browser interaction NOT RUN. |
| Loading, empty, error, unauthorized states | PARTIAL | Safe API error/empty behavior exists; visual loading and empty browser states not inspected. |
| Mobile layout | NOT RUN | Responsive CSS exists; no browser screenshot or viewport test. |
| ER diagram | PASS | Mermaid source `docs/ER_Diagram.mmd`; no rendered diagram image. |
| Relational schema/keys/constraints | PASS | `docs/relational-schema.md`, executable DDL. |
| 1NF/2NF/3NF and FDs | PASS | `docs/normalization.md` and report section. |
| DDL and seeded INSERT/UPDATE/DELETE examples | PASS | `backend/db/schema.sql`, `backend/db/seed.sql`, `backend/db/programs.sql`, reset scripts. |
| At least 15 distinct retrieval queries | PASS | 17 numbered queries in `backend/db/queries.sql`; execution output in `evidence/queries-output.txt`. |
| Oracle SQL retrieval-query dialect | NOT RUN | 17 corresponding queries are in `backend/db/oracle/06_queries.sql`; Oracle database unavailable for execution. |
| Query concepts (joins, outer/self joins, aggregates, grouping, having, subqueries, set operations) | PASS | Distinct queries 1–17; run output captured. |
| Two tested views | PASS | `v_assignment_summary`, `v_faculty_summary`; invocation output in `evidence/programs-output.txt`. |
| Two indexes and existence evidence | PASS | Information schema output in `evidence/programs-output.txt`. |
| Two stored procedures | PASS | Both invoked with output. |
| Two functions | PASS | Count and criterion average invoked with outputs. |
| Cursor program | PASS | `sp_cursor_faculty_summaries` processed two faculty rows. |
| Two triggers | PASS | Seed insert and update audit triggers verified; captured update count changed 3→4. Closed-window trigger returned SQLSTATE 45000. |
| Oracle PL/SQL programs, triggers, transactions, privileges | NOT RUN | Oracle DDL, seed, routines, cursor, trigger demos, transaction and privilege examples are in `backend/db/oracle/`; Oracle engine unavailable. |
| COMMIT / ROLLBACK / SAVEPOINT | PASS | Script executed; output in `evidence/transactions-output.txt`. |
| GRANT / REVOKE | PASS | `SHOW GRANTS` confirmed SELECT then its absence; output captured. |
| NoSQL example | PASS | Illustrative JSON aggregate document in report. No NoSQL server is required. |
| Sufficient deterministic seed cases | PASS | Six, three, and zero response groups; one student task remains available after reset. |
| Genuine database outputs | PASS | Captured MySQL command output in `evidence/`. |
| Genuine website screenshots | NOT RUN | No screenshot captured: Edge headless aborted on GPU process failure; Firefox launch was denied by the execution policy. Manual checklist supplied. |
| Lab report Markdown and DOCX | PARTIAL | Both files generated; DOCX OpenXML package/XML checked. Word COM could not run in this session, so TOC field refresh and visual layout check NOT RUN. |
| University report section sequence | PASS | Report has core sections 1–5 with detailed requested sections and appendix. Exact template unavailable. |
| Report test table and limitations | PASS | Test outcomes and unrun cases labeled. |
| Clean-start setup | PARTIAL | MySQL init and database setup scripts run locally; full setup is machine-specific and not rehearsed on a clean second machine. |
| Demo rehearsed twice | NOT RUN | One main student and one analytics pass was exercised; two full end-to-end rehearsals not completed. |
| No secrets in committed/example files | PASS | `.env.example` contains placeholders; seed accounts are fictional development credentials. |

## Remaining work for a fully complete delivery
1. Add coordinator/admin CRUD for the remaining reference entities.
2. Test duplicate SQL constraint rejection directly and complete all remaining direct API role checks.
3. Exercise chart selectors, accessible tables, and guided tours in a browser; capture screenshots and inspect mobile layout.
4. Open the DOCX in Word, refresh the TOC, and inspect pagination/cover formatting.
5. Rehearse full setup and the demo twice on the target machine.
6. Obtain the absent university template and assignment files, then update the report's exact cover styling and citations.
7. Run the scripts in `backend/db/oracle/` on Oracle XE/Free with SQL Developer/SQL*Plus and replace NOT RUN with captured evidence only after execution.
