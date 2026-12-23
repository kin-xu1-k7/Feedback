import fs from 'node:fs';

const path = 'Student_Feedback_RDBMS_Lab_Report.md';
let report = fs.readFileSync(path, 'utf8').replace(/\r\n/g, '\n');
const replace = (from, to) => { if (!report.includes(from)) console.log(`Not found: ${from.slice(0, 55)}`); report = report.replace(from, to); };
const figuresStart = report.indexOf('# List of Figures\n');
const tablesStart = report.indexOf('# List of Tables\n', figuresStart);
const abbreviationsStart = report.indexOf('# List of Abbreviations\n', tablesStart);
if (figuresStart >= 0 && tablesStart > figuresStart && abbreviationsStart > tablesStart) {
  report = report.slice(0, figuresStart) + `# List of Figures

- Figure 2.1 System architecture.
- Figure 2.2 Shared login screen.
- Figure 2.3 Student portal feedback task.
- Figure 2.4 Faculty analytics overview.
- Figure 2.5 Faculty criterion trends.
- Figure 2.6 Coordinator overview.
- Figure 2.7 Coordinator course and offering management.
- Figure 2.8 Administrator portal.
- Figure 2.9 Faculty performance snapshot.
- Figure 2.10 Cumulative feedback trend.
- Figure 3.1 ER diagram.
- Figure 5.1 Seeded feedback visualization.

# List of Tables

- Table 1.1 Functional requirements.
- Table 2.11 Captured cumulative rating output.
- Table 2.12 Software requirements.
- Table 5.1 Seeded output.
- Table 6.1 Query objectives and interpretations.
- Table 7.1 Database object inventory.
- Table 10.1 Test evidence and status.

` + report.slice(abbreviationsStart);
}

replace('## ER Diagram\n\n', '## ER Diagram\n\n![Schema-derived ER diagram with ten implemented entities and their keys and cardinalities](report_assets/diagrams/ER_Diagram.png)\n\n');
replace('A feedback row has four criterion-rating rows.', 'The application writes four criterion-rating rows per feedback submission. The schema allows at most one row for each of the four enum criteria, but does not enforce that all four exist; this is an application-level invariant.');
replace('Each feedback record has exactly four criterion rating rows and can have multiple audit events.', 'The application creates four criterion rows for each submission; the DDL key and enum prevent duplicate or unknown criteria but do not require four rows to exist. A feedback record can have multiple audit events.');
replace('Dates must meet term consistency checks.', 'DDL checks `starts_on < ends_on` and `feedback_opens <= feedback_closes`; it does not require the feedback window to fall within the academic term.');
replace('**Figure 3. Seeded feedback summary visualization.**', '**Figure 5.1. Seeded feedback summary visualization.**');
replace('**Table 4. Seeded output.**', '**Table 5.1. Seeded output.**');
replace('**Table 5. Captured cumulative rating output from the authorized analytics API.**', '**Table 2.11. Captured cumulative rating output from the authorized analytics API.**');
replace('**Table 1. Functional requirements.**', '**Table 1.1. Functional requirements.**');
replace('**Table 2. Software requirements.**', '**Table 2.12. Software requirements.**');
replace('- Figure 3.1 Schema-derived ER diagram.', '- Figure 2.11 Captured trend output table.\n- Figure 3.1 Schema-derived ER diagram.\n- Figure 5.1 Seeded feedback visualization.');
replace('- Table 3 Query coverage and interpretations.', '- Table 5.1 Seeded output.\n- Table 6.1 Query coverage and interpretations.\n- Table 7.1 Database objects and status.\n- Table 10.1 Test evidence and status.');
replace('**Table 3. Test evidence and status.** PASS means executed in this environment; NOT RUN means not tested. Database scripts and stored objects were executed as documented. Website checks include JavaScript syntax, home/health endpoints, role API data, and the aggregate history query. Browser-driven interaction, filter selection, tour operation, and responsive visual inspection remain unverified. The initial web submit implementation exposed a separate-connection transaction issue; it was corrected to run feedback plus all four ratings in one CLI connection transaction, then retested successfully.', 'Execution status uses PASS only when captured execution evidence exists, PARTIAL when some but not all steps were verified, and NOT EXECUTED when the action was not performed. Full test details follow and are also included in `TEST_RESULTS.md`. The report-generation pass itself used only read-only SQL.');

const queryMatrix = `### Table 6.1 - Query objective, category, and actual-result interpretation

| Query | Category and objective | Actual result interpretation |
|---:|---|---|
| 1 | Multi-table INNER JOIN: connect each response to student code, course, faculty, and term. | 11 rows represent the current feedback records; comments are not selected. |
| 2 | LEFT JOIN: retain all assignments, including those with no feedback. | Four current assignments appear with counts 6, 3, 1, and 1. |
| 3 | Self-join: pair faculty within the same department. | F100 and F101 form one same-department pair. |
| 4 | COUNT and AVG by faculty. | Faculty groups show 7 and 4 responses in the current data. |
| 5 | COUNT and AVG by course. | Three courses appear; CSE201 has nine responses, and two others have one each. |
| 6 | GROUP BY criterion and assignment. | Four criterion result rows per assignment show counts and means. |
| 7 | HAVING threshold filter. | Only assignment 1 meets the five-response threshold. |
| 8 | Scalar subquery against the global rating mean. | Feedback groups above the current global mean are returned. |
| 9 | Correlated EXISTS: find faculty who have responses. | Both faculty codes have at least one response. |
| 10 | Correlated NOT EXISTS: find faculty with no assignment. | Genuine empty result; both current faculty have assignments. |
| 11 | UNION of assigned course IDs and those with responses. | Course IDs 1, 2, and 3 appear once each. |
| 12 | Set difference implemented with NOT EXISTS. | Genuine empty result; each current course has feedback. |
| 13 | Date sort and LIMIT for recent responses; mask free-text comments. | Five latest records are returned with a privacy-safe comment marker. |
| 14 | Term-level grouping with COUNT, SUM, and AVG. | Fall 2026 has four assignments and 11 responses in this live state. |
| 15 | Rating distribution by criterion and value. | Shows actual counts across four criteria and rating values. |
| 16 | Anti-join: students without a response to assignment 3. | Six student codes have not responded to assignment 3. |
| 17 | Read from the assignment summary view. | Four rows show per-assignment response counts and averages. |
| 18 | CASE: label threshold availability by assignment. | Assignment 1 is AVAILABLE; the other three are SUPPRESSED. |

`;
if (!report.includes('### Table 6.1 - Query objective, category, and actual-result interpretation')) {
  report = report.replace('# Chapter 7 - Advanced Database Features', `${queryMatrix}# Chapter 7 - Advanced Database Features`);
} else {
  const firstMatrix = report.indexOf('### Table 6.1 - Query objective, category, and actual-result interpretation');
  const secondMatrix = report.indexOf('### Table 6.1 - Query objective, category, and actual-result interpretation', firstMatrix + 1);
  if (secondMatrix >= 0) {
    const nextChapter = report.indexOf('# Chapter 7 - Advanced Database Features', secondMatrix);
    if (nextChapter > secondMatrix) report = report.slice(0, secondMatrix) + report.slice(nextChapter);
  }
}

const tests = fs.readFileSync('TEST_RESULTS.md', 'utf8');
const summary = tests.slice(tests.indexOf('## Summary'), tests.indexOf('## Data and Safety Notes')).trim();
const testStart = report.indexOf('Execution status uses PASS only');
const testEnd = report.indexOf('# Chapter 11 - Limitations and Future Enhancements', testStart);
if (testStart >= 0 && testEnd > testStart) report = report.slice(0, testStart) + summary + '\n\n' + report.slice(testEnd);

const conclusionPara = 'The system connects a normalized MySQL database and its SQL lab artefacts to a role-protected local website. The website includes a workflow-oriented landing page, a student task completion visualization, threshold-protected faculty time-series and criterion charts with response-volume context, same-term course comparison, accessible chart tables, role-specific guided tours, assignment summaries, and filters based on authorized results. The trend snapshot is short because the deterministic seed contains only six qualifying dated responses; the app does not invent a longer history.';
replace(conclusionPara, '');
if (!report.includes('The system connects a normalized MySQL database and role-protected browser application.')) {
  replace('# Chapter 12 - Conclusion\n\n', '# Chapter 12 - Conclusion\n\nThe system connects a normalized MySQL database and role-protected browser application. The application supports student feedback tasks, faculty aggregate analytics, and coordinator/administrator course setup. The SQL work demonstrates 18 retrieval queries, views, indexes, stored routines, a cursor, triggers, transactions, and privilege changes. MySQL scripts and web behavior have execution evidence; Oracle is source-only and unverified, and NoSQL is conceptual. These conclusions are bounded by the captured data and the limitations in Chapter 11.\n\n');
}
replace('The project remains a local academic demonstration.', '## Existing limitations\n\nThe project remains a local academic demonstration.');
replace('A full mobile and interactive browser rehearsal remains a follow-up.', '');
replace('# Chapter 12 - Conclusion\n\n', '# Chapter 12 - Conclusion\n\n');
const limitHeading = report.indexOf('## Existing limitations');
const conclusionHeading = report.indexOf('# Chapter 12 - Conclusion', limitHeading);
if (limitHeading >= 0 && conclusionHeading > limitHeading) {
  const limitations = `## Existing limitations

The application is a local academic demonstration. Coordinator and Administrator can create/list courses and assign offerings, but editing/deleting reference records and account administration are absent. The Node server invokes the local MySQL CLI synchronously for each query instead of using a pooled driver and prepared statements; this is unsuitable for an exposed deployment. The local app configuration uses a local root database account and has not had a production security audit. The dashboard threshold is fixed at five responses and has not been validated against institutional policy. The seed is small and does not support faculty ranking claims.

The database schema does not enforce exactly four rating rows per feedback record; the application transaction writes them. \`feedback_audit.feedback_id\` intentionally has no foreign key, so orphaned audit references are possible if records are manually changed. The schema does not ensure that a feedback window falls within its academic term. No NoSQL service or backup/recovery workflow is implemented.

Live Edge screenshots verify desktop rendering and role dashboards. Filters, CSV downloads, offering form submission through the browser, guided tours, mobile breakpoints, keyboard-only interaction, and assistive technology remain unverified.

### Future enhancements

- Use a maintained MySQL driver with prepared statements, connection pooling, and a dedicated least-privilege database account.
- Add automated API and browser tests, then verify mobile sizes, keyboard paths, and assistive technology.
- Add audited account lifecycle and course/term editing tools with explicit permission boundaries.
- Define backup, restore, retention, monitoring, and recovery procedures.
- Capture EXPLAIN plans and benchmark larger datasets before changing indexes.
- Consider aggregate-only caching if measurement shows that dashboard query volume warrants it.
- Evaluate a document store only if flexible questionnaire metadata or event payloads become a real requirement.

`;
  report = report.slice(0, limitHeading) + limitations + report.slice(conclusionHeading);
}
const duplicateConclusion = 'The project demonstrates how a normalized relational model, constraints, SQL retrieval, stored programs, and role-protected web workflows can work together. Execution evidence confirms the MySQL implementation and four portal dashboards. Testing also identifies limits: reference-data editing and account management are absent; UI interactions beyond read-only dashboard navigation are not fully exercised; Oracle is source-only and unverified; NoSQL is conceptual. These conclusions are bounded by the captured sample data and local environment.';
replace(duplicateConclusion, 'The implementation also demonstrates relational integrity, normalization, confidentiality thresholds, transactional writes, and role-based access. Its verified scope is the local MySQL application; proposed or unexecuted work is kept separate from those results.');

const referencesStart = report.indexOf('# References\n');
const appendixStart = report.indexOf('# Database Source Code Appendix', referencesStart);
if (referencesStart >= 0 && appendixStart > referencesStart) {
  report = report.slice(0, referencesStart) + `# References

1. Project requirements document, \`PRD.md\`, workspace version 1.0.
2. Oracle, *MySQL 8.0 Reference Manual*, https://dev.mysql.com/doc/refman/8.0/en/ (accessed 22 October 2026).
3. Node.js, *Node.js v24 API Documentation*, https://nodejs.org/docs/latest-v24.x/api/ (accessed 22 October 2026).
4. Project implementation and evidence files: \`backend/app.js\`, \`frontend/public/index.html\`, \`backend/db/\`, \`docs/\`, and \`evidence/\`.
5. Oracle scripts in \`backend/db/oracle/\` are unverified because Oracle Database was not available.

` + report.slice(appendixStart);
}
report = report.replaceAll('DemoReader!26', 'REPLACE_WITH_UNIQUE_DEMO_SECRET');
report = report.replace(/(## Existing limitations\n\n)(?:\s*## Existing limitations\n\n)+/g, '$1');

const qSrcStart = report.indexOf('## backend/db/queries.sql');
const qSrcEnd = report.indexOf('## backend/db/schema.sql', qSrcStart);
if (qSrcStart >= 0 && qSrcEnd > qSrcStart) {
  const querySource = fs.readFileSync('backend/db/queries.sql', 'utf8').trim();
  report = report.slice(0, qSrcStart) + '## backend/db/queries.sql\n\n```sql\n' + querySource + '\n```\n\n' + report.slice(qSrcEnd);
}

if (!report.includes('### Illustrative decomposition and anomalies')) {
  report = report.replace('# Chapter 5 - Database Implementation: DDL and DML', `### Illustrative decomposition and anomalies

The actual schema is normalized. This wide relation is a counterfactual pre-normalized design example, not an implemented table:

\`FEEDBACK_WIDE(student_code, student_name, course_code, course_title, faculty_code, faculty_name, term_name, criterion, rating)\`

Repeating course, faculty, and term descriptions for every rating could create update anomalies (a course title change must update many rows), insertion anomalies (a course cannot be stored until a response exists), and deletion anomalies (deleting the last response can remove the only stored course description). The project decomposes these facts into \`STUDENT\`, \`COURSE\`, \`FACULTY\`, \`ACADEMIC_TERM\`, \`FACULTY_COURSE\`, \`FEEDBACK\`, and \`FEEDBACK_RATING\`. This example explains the design; it does not claim the implemented schema violates a normal form.

# Chapter 5 - Database Implementation: DDL and DML`);
}

if (!report.includes('### DDL and safe DML examples')) {
  report = report.replace('## Sample Data and Query Output', `### DDL and safe DML examples

This excerpt matches the implemented rating relation in \`backend/db/schema.sql\`:

\`\`\`sql
CREATE TABLE feedback_rating (
    feedback_id INT NOT NULL,
    criterion ENUM('clarity','engagement','preparedness','helpfulness') NOT NULL,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    PRIMARY KEY (feedback_id, criterion),
    FOREIGN KEY (feedback_id) REFERENCES feedback(feedback_id)
        ON DELETE RESTRICT
);
\`\`\`

The seed inserts a fictional response using actual seed keys:

\`\`\`sql
INSERT INTO feedback (feedback_id, student_id, assignment_id, comment, submitted_at)
VALUES (1, 1, 1, 'Clear examples', '2026-10-05');
\`\`\`

The UPDATE follows the captured rollback demonstration. The DELETE is illustrative for a disposable clone only; it was not run during report generation.

\`\`\`sql
START TRANSACTION;
UPDATE course SET title = 'Temporary title' WHERE course_id = 1;
ROLLBACK;

START TRANSACTION;
DELETE FROM course WHERE course_code = 'LAB-DISPOSABLE';
ROLLBACK;
\`\`\`

## Sample Data and Query Output`);
}

if (!report.includes('### Proposed document fields and operations')) {
  report = report.replace('# Chapter 10 - Testing and Results', `### Proposed document fields and operations

The example document is a proposed aggregate-cache record, not application storage. \`facultyCode\`, \`courseCode\`, and \`term\` are lookup dimensions; \`responseCount\` provides coverage context; \`criterionAverage\` stores one numeric value for each supported criterion. It deliberately contains no student identifiers or comments.

Illustrative MongoDB operations, not run and not integrated:

\`\`\`javascript
db.dashboard_cache.findOne(
  { facultyCode: "F100", courseCode: "CSE201", term: "Fall 2026" },
  { _id: 0 }
)

db.dashboard_cache.updateOne(
  { facultyCode: "F100", courseCode: "CSE201", term: "Fall 2026" },
  { $set: { responseCount: 6, criterionAverage: { clarity: 4.0, engagement: 5.0, preparedness: 4.0, helpfulness: 5.0 } } },
  { upsert: true }
)
\`\`\`

The relational implementation remains the system of record because assignments, terms, feedback, and ratings require keys and referential integrity. A cache could reduce repeated aggregate reads when demand is measured, but it could become stale after edits and needs expiry/invalidation. If added, it should be refreshed transactionally or asynchronously from MySQL, restricted to aggregate fields, and protected from unauthorized cross-role reads. No MongoDB/Redis package, connection setting, or database exists in this project.

# Chapter 10 - Testing and Results`);
}

const oldObjects = '| Triggers | 3 | Insert/update audit and feedback-window enforcement | Audit count changed; closed-window insert raised SQLSTATE 45000 |';
replace(oldObjects, oldObjects);
if (!report.includes('**Table 7.1. Database object inventory and implementation status.**')) {
  replace('## Views, Indexes, Procedures, Functions, Cursor and Triggers\n\n', '## Views, Indexes, Procedures, Functions, Cursor and Triggers\n\n**Table 7.1. Database object inventory and implementation status.** The cursor is implemented as a third procedure in `backend/db/programs.sql`.\n\n');
}
const objectCaption = '**Table 7.1. Database object inventory and implementation status.** The cursor is implemented as a third procedure in `backend/db/programs.sql`.';
const firstObjectCaption = report.indexOf(objectCaption);
const secondObjectCaption = report.indexOf(objectCaption, firstObjectCaption + 1);
if (secondObjectCaption >= 0) report = report.slice(0, secondObjectCaption) + report.slice(secondObjectCaption + objectCaption.length).replace(/^\n\n/, '\n');
replace('MySQL stored routines use SQL/PSM and are not Oracle PL/SQL.', '`v_faculty_summary` averages assignment-level means without response weighting; the application analytics endpoint can calculate response-weighted values from assignment records. Views simplify repeat SELECTs but do not guarantee faster plans or replace row-level authorization. The expected index use was not confirmed with EXPLAIN. MySQL stored routines use SQL/PSM and are not Oracle PL/SQL.');
replace('## Transactions, GRANT and REVOKE\n\n', `## Transactions, GRANT and REVOKE

### Transaction properties

The API writes a feedback row and its criterion rows together. Atomicity prevents a partial response; consistency comes from keys, uniqueness, rating checks, application validation, and the feedback-window trigger. InnoDB isolation governs concurrent access; no isolation-level override was configured. COMMIT makes a successful transaction durable under database storage guarantees. ROLLBACK discards active work, and SAVEPOINT permits partial rollback within a transaction. MySQL DDL is not part of the rollback demonstration and can cause implicit commits.

### Application roles and database grants

| Role | Application permissions observed in source |
|---|---|
| Student | Own task list and feedback submit/edit; analytics denied. |
| Faculty | Aggregate analytics scoped to the signed-in faculty profile. |
| Coordinator | Aggregate analytics, course listing/creation, and offering assignment. |
| Administrator | System-wide aggregate analytics and the same course setup actions. |

These are application-level session and role checks. The local academic app connects through a configured MySQL CLI account; the local default is root, which is not a least-privilege deployment account. The separate GRANT example gives SELECT on one summary view to a disposable reader, demonstrates REVOKE, and drops that reader; it does not change the application's connection privileges.

`);

const outputs = fs.readFileSync('SQL_Implementation/MySQL/query-results-current.txt', 'utf8');
if (!report.includes('## Appendix B - Current MySQL Query Outputs')) report += '\n\n## Appendix B - Current MySQL Query Outputs\n\nThese result sets were captured from the current `feedback_demo` database on 22 October 2026. All 18 statements are SELECT-only. Query 13 masks free-text feedback; other cells are unaltered MySQL batch output. The current database includes earlier smoke-test records and differs from the canonical seed.\n\n```text\n' + outputs + '\n```\n';
fs.writeFileSync(path, report, 'utf8');
console.log(`Updated ${path}; embedded 18 query outputs and ${summary.split(/\r?\n/).filter(line => line.startsWith('|')).length - 2} detailed test rows.`);
