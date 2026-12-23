# Product Requirements Document (PRD)

## Student Feedback and Faculty Performance Analysis System

**Document type:** Product Requirements Document\
**Project category:** RDBMS Lab Project --- Application Development\
**Academic context:** B.Tech Computer Science and Engineering, Manipal
University Jaipur\
**Document status:** Implementation specification\
**Version:** 1.0

------------------------------------------------------------------------

## 1. Project Overview

The **Student Feedback and Faculty Performance Analysis System** is a
database-driven application for recording student feedback about faculty
and analyzing the resulting feedback data. The project is intended to
demonstrate relational database design and the SQL/PL/SQL concepts
specified in the RDBMS Lab Project assignment.

The system will maintain related records for students, faculty members,
courses or subjects, feedback submissions, and performance summaries. It
will support feedback recording, retrieval, aggregation, and reporting
through relational queries and database objects.

The assignment identifies this topic as requiring **relational
modelling, aggregate queries, subqueries, views, and a NoSQL
introduction**. The common requirements for all listed projects
additionally require ER modelling, normalization up to Third Normal Form
(3NF), DDL/DML, at least 15 retrieval queries, views, indexes, joins,
PL/SQL programs, transaction control, privilege management, sample
outputs, and documentation.

### 1.1 Problem Statement

Student feedback and faculty performance information needs a structured
way to be recorded and queried. Without a properly designed relational
database, feedback records may be inconsistent, difficult to associate
with the correct student, faculty member, or course, and difficult to
summarize meaningfully.

The project will provide a normalized database structure and a set of
database operations that make feedback records manageable and enable
faculty-level and course-level analysis. The system must demonstrate the
assigned RDBMS concepts rather than expand into an unrelated
institutional management platform.

### 1.2 Objectives

1.  Design an ER model for the entities and relationships required by
    the feedback system.
2.  Convert the ER model into relational tables with appropriate primary
    keys, foreign keys, data types, and constraints.
3.  Normalize the relational design up to 3NF and document the result.
4.  Store and maintain student, faculty, course, and feedback records.
5.  Support feedback submission and the required insert, update, delete,
    and retrieval operations.
6.  Generate meaningful feedback summaries using aggregate functions,
    grouping, filtering, joins, and subqueries.
7.  Demonstrate the required views, indexes, procedures, functions,
    cursor-based program, and triggers.
8.  Demonstrate transaction control and database user privilege
    management.
9.  Identify a suitable NoSQL use case and provide a simple document or
    key-value representation.
10. Test the database using sample data and preserve query results as
    evidence for the project report and demonstration.

### 1.3 Project Scope

**In scope** - Relational modelling and database schema creation. -
Student, faculty, course/subject, and feedback records. - Feedback entry
and maintenance. - Retrieval of feedback by relevant student, faculty,
and course dimensions. - Aggregate analysis of feedback and faculty
performance based on recorded feedback. - SQL and PL/SQL demonstrations
required by the assignment. - Sample data, test cases, query outputs, ER
diagram, relational schema, and project documentation. - A brief
demonstration of the working database/application.

**Out of scope unless separately required by the instructor** -
Production deployment, cloud hosting, or mobile applications. -
Integration with a university's real student information system. -
Automated collection of student or faculty information from external
services. - Machine-learning-based faculty ranking or prediction. -
Payroll, attendance management, course registration, examinations, or a
complete learning management system. - Real-time notifications, payment
functionality, and unrelated administrative modules. - Claims that
feedback alone provides a complete or objective measure of teaching
quality.

### 1.4 Product Scenarios

1.  **Submit feedback:** A student selects the relevant course and
    faculty member, enters feedback and ratings, and submits the record.
    The system validates the input and stores the feedback.
2.  **Review feedback:** An authorized user retrieves feedback records
    using relevant filters such as faculty, course, or time period, if
    the selected schema stores the necessary period information.
3.  **Analyze performance:** A user runs aggregate queries to calculate
    measures such as feedback count and average rating for a faculty
    member or course.
4.  **Maintain records:** A database operator inserts, updates, or
    deletes appropriate records while respecting referential integrity.
5.  **Demonstrate database features:** The project operator runs views,
    indexes, joins, subqueries, procedures, functions, cursor logic,
    triggers, transaction statements, and privilege commands, and
    records their outputs.

------------------------------------------------------------------------

## 2. Requirement Analysis

### 2.1 Stakeholders and Target Users

  -----------------------------------------------------------------------
  Stakeholder / role                  Purpose
  ----------------------------------- -----------------------------------
  Student                             Provides feedback about a course or
                                      faculty member.

  Faculty member                      May be a subject of feedback;
                                      access to individual feedback is
                                      not assumed by this PRD.

  Project operator / database         Maintains sample data, runs
  administrator                       SQL/PL/SQL objects, manages
                                      privileges, and demonstrates the
                                      system.

  Evaluator / instructor              Reviews the database design,
                                      SQL/PL/SQL implementation, test
                                      evidence, report, and
                                      demonstration.
  -----------------------------------------------------------------------

The assignment does not prescribe a login system or a detailed
role-based application interface. Database privilege management using
`GRANT` and `REVOKE` is explicitly required; a full authentication and
authorization application should not be added unless separately
instructed.

### 2.2 Functional Requirements

Requirements are assigned identifiers to make implementation and testing
traceable.

#### FR-01 --- Maintain student records

The database shall support inserting, retrieving, updating, and deleting
student records as appropriate for the project. Each student shall have
a unique primary key. Required fields and validation rules shall be
documented in the relational schema.

#### FR-02 --- Maintain faculty records

The database shall support inserting, retrieving, updating, and deleting
faculty records as appropriate. Each faculty member shall have a unique
primary key.

#### FR-03 --- Maintain course or subject records

The database shall store course/subject records so that feedback can be
associated with the relevant academic context. Each course/subject shall
have a unique primary key.

#### FR-04 --- Record feedback

The database shall store feedback records linked through foreign keys to
the relevant student, faculty member, and course/subject. A feedback
record shall include a primary key and the rating/comment fields
selected in the final schema. The design shall specify which fields are
mandatory and enforce valid rating ranges with constraints where numeric
ratings are used.

The assignment does not specify a rating scale, mandatory comment,
anonymity policy, or whether a student may submit more than one response
for the same faculty-course combination. These decisions must be
confirmed with the instructor or documented as project assumptions
before implementation.

#### FR-05 --- Validate relational integrity

The database shall use primary keys, foreign keys, `NOT NULL`, `UNIQUE`,
`CHECK`, or other suitable constraints where applicable. Invalid
references and invalid rating values shall be rejected by the database.

#### FR-06 --- Perform data manipulation

The project shall demonstrate `INSERT`, `UPDATE`, and `DELETE`
operations on suitable tables. The sample dataset shall be sufficient to
exercise the main relationships and analysis queries.

#### FR-07 --- Retrieve feedback records

The database shall support queries to retrieve feedback by relevant
criteria, including faculty member, course/subject, and associated
student where the access model permits. Queries shall use joins and
filters as appropriate.

#### FR-08 --- Analyze faculty feedback

The system shall provide aggregate queries for faculty feedback
analysis. At minimum, the query set shall demonstrate counts and
averages where supported by the chosen rating model. Results must be
derived from stored data; the system shall not hard-code performance
results.

#### FR-09 --- Analyze course-level feedback

The database shall support aggregate summaries grouped by
course/subject, including feedback counts and rating averages where
applicable.

#### FR-10 --- Compare feedback summaries

The query set shall demonstrate grouped comparisons and filtered
aggregate results, including `GROUP BY` and `HAVING`. Any ordering or
comparison must be based on explicit query logic and the available
sample data.

#### FR-11 --- Use subqueries and set operations

The SQL deliverable shall include relevant nested/subqueries and set
operations as part of the minimum retrieval-query requirement.

#### FR-12 --- Provide database views

The project shall implement at least **two views** relevant to feedback
retrieval or aggregate analysis. Each view shall have a documented
purpose and a test query demonstrating its output.

#### FR-13 --- Provide indexes

The project shall implement at least **two indexes** on appropriate
columns. Index selection and purpose shall be documented. The
implementation shall avoid creating redundant indexes without
justification.

#### FR-14 --- Implement stored procedures

The project shall implement at least **two procedures** relevant to the
system, such as a procedure to retrieve or summarize feedback for a
specified faculty member or course. Procedure parameters and expected
results shall be documented.

#### FR-15 --- Implement functions

The project shall implement at least **two functions** relevant to
feedback data, such as a function that returns an aggregate rating or a
feedback count for a specified entity. Return types and behavior for
missing data shall be documented.

#### FR-16 --- Implement a cursor-based program

The project shall include at least **one cursor-based PL/SQL program**
that iterates through a relevant set of feedback or faculty-summary
records and demonstrates meaningful processing.

#### FR-17 --- Implement triggers

The project shall implement at least **two triggers** relevant to data
integrity or feedback maintenance. Each trigger shall have a clear
documented purpose and a test demonstrating when it fires. Trigger
behavior must not duplicate constraints unnecessarily or introduce
hidden changes that are difficult to explain.

#### FR-18 --- Demonstrate transaction control

The project shall demonstrate `COMMIT`, `ROLLBACK`, and `SAVEPOINT`
using a transaction scenario with verifiable before-and-after results.

#### FR-19 --- Demonstrate database privileges

The project shall demonstrate suitable `GRANT` and `REVOKE` statements.
The report shall identify the database user or role to which each
privilege applies and show the effect where the chosen RDBMS environment
permits testing.

#### FR-20 --- Demonstrate a NoSQL representation

The project shall identify one suitable use case for representing a
feedback-related record or summary in a NoSQL model and provide a simple
document or key-value representation. This is an introductory
demonstration, not a requirement to replace the relational database with
a NoSQL system.

#### FR-21 --- Provide sample outputs

The project shall include sample records and captured outputs for the
required SQL queries and database programs. Outputs must correspond to
the submitted SQL/PL/SQL source and must be reproducible from the
documented sample data.

#### FR-22 --- Provide project artefacts

The final submission shall include the ER diagram, relational schema,
SQL/PLSQL source code, sample outputs, and a short demonstration, as
specified by the assignment.

### 2.3 Non-Functional Requirements

#### NFR-01 --- Data integrity

Primary keys, foreign keys, and appropriate constraints shall prevent
duplicate identifiers, invalid references, and invalid rating values
where applicable.

#### NFR-02 --- Normalization

The relational schema shall be documented and normalized up to **Third
Normal Form (3NF)**. The report shall explain the main normalization
decisions and avoid unnecessary duplication of student, faculty, course,
and feedback data.

#### NFR-03 --- Query correctness

All submitted queries and database programs shall execute successfully
in the selected RDBMS environment and produce outputs consistent with
the sample data.

#### NFR-04 --- Maintainability

Tables, columns, views, indexes, procedures, functions, and triggers
shall use clear, consistent names. SQL source shall be organized and
commented sufficiently for evaluation.

#### NFR-05 --- Reproducibility

The database shall be buildable from the submitted schema and setup
scripts. Sample-data and test steps shall be documented so an evaluator
can reproduce the demonstrated results.

#### NFR-06 --- Security demonstration

Database access shall be demonstrated using the required privilege
commands. The project shall not expose real student feedback or personal
information; sample data should be fictional.

#### NFR-07 --- Usability of deliverables

The ER diagram, relational schema, source files, query outputs, and
report shall be organized and legible, enabling an evaluator to trace
requirements to implementation evidence.

#### NFR-08 --- Scope discipline

The implementation shall prioritize the RDBMS learning outcomes listed
in the assignment. Additional functionality shall not displace or
prevent completion of mandatory database requirements.

No numeric performance, availability, scalability, or
production-security targets are specified in the uploaded assignment;
such targets are not assumed by this PRD.

### 2.4 Use Case Scenarios

#### UC-01 --- Submit student feedback

-   **Primary actor:** Student
-   **Preconditions:** The referenced student, faculty member, and
    course/subject records exist.
-   **Main flow:**
    1.  The student or project operator prepares a feedback record.
    2.  The relevant student, faculty, and course identifiers are
        selected.
    3.  The rating and any supported feedback fields are supplied.
    4.  The database validates required values and foreign-key
        references.
    5.  The record is inserted.
    6.  A retrieval query confirms that the record exists.
-   **Alternative flow:** If a required field, reference, or rating
    value is invalid, the database rejects the insert and the error is
    documented.
-   **Postcondition:** A valid feedback record is stored.

#### UC-02 --- View faculty feedback summary

-   **Primary actor:** Project operator / evaluator
-   **Preconditions:** Faculty and feedback records exist.
-   **Main flow:**
    1.  The actor runs the relevant summary query or procedure.
    2.  The database joins faculty and feedback data.
    3.  Aggregate functions calculate the defined measures.
    4.  The output displays the summary for the requested faculty member
        or faculty set.
-   **Postcondition:** A reproducible feedback summary is returned from
    stored data.

#### UC-03 --- View course feedback summary

-   **Primary actor:** Project operator / evaluator
-   **Preconditions:** Course and feedback records exist.
-   **Main flow:** Run a grouped query or view that summarizes feedback
    by course/subject and inspect the returned counts and applicable
    rating measures.
-   **Postcondition:** The course-level summary is available for
    evaluation.

#### UC-04 --- Maintain a feedback record

-   **Primary actor:** Database operator
-   **Preconditions:** The target record exists and the operation is
    permitted.
-   **Main flow:** Update or delete a selected record, check the
    resulting database state, and demonstrate the effect on relevant
    summaries.
-   **Exception handling:** Referential-integrity rules and transaction
    behavior must be respected.
-   **Postcondition:** The requested change is reflected consistently in
    the database.

#### UC-05 --- Demonstrate transaction recovery

-   **Primary actor:** Database operator / evaluator
-   **Main flow:** Begin a transaction, perform a test change, create a
    savepoint where supported, demonstrate rollback behavior, and commit
    a separate intended change. Query the data before and after to
    verify the result.
-   **Postcondition:** The effect of `COMMIT`, `ROLLBACK`, and
    `SAVEPOINT` is evidenced.

#### UC-06 --- Demonstrate a trigger

-   **Primary actor:** Database operator / evaluator
-   **Main flow:** Perform the operation that should activate a trigger,
    then query the affected data or inspect the expected behavior.
-   **Postcondition:** Trigger execution is demonstrated with a
    reproducible test.

### 2.5 Other Software Engineering Methodologies

The project report shall use the methodology headings in the university
report format where applicable. A simple iterative workflow is suitable
for this database assignment:

1.  Confirm assumptions and requirements.
2.  Create the ER model.
3.  Convert the model to relational tables and normalize to 3NF.
4.  Implement schema and sample data.
5.  Implement and test required SQL/PL/SQL features.
6.  Capture outputs, prepare documentation, and perform the
    demonstration.

The uploaded files do not mandate a particular lifecycle methodology,
project-management framework, or software development tool beyond
recommending Oracle Database with SQL Developer for PL/SQL-based
projects or MySQL Workbench for MySQL projects.

------------------------------------------------------------------------

## 3. System Design

### 3.1 Design Goals

1.  Model the feedback domain with clear relationships and minimal
    redundancy.
2.  Maintain referential integrity between students, faculty,
    courses/subjects, and feedback.
3.  Support the assigned analysis using aggregate queries, subqueries,
    joins, and views.
4.  Demonstrate each mandatory RDBMS concept in a way that can be tested
    independently.
5.  Keep the database design and implementation simple enough to explain
    during evaluation.
6.  Make all test data and outputs reproducible from submitted scripts.

### 3.2 System Architecture

The minimum required architecture is a relational database with a
documented set of SQL/PL/SQL artefacts. A user interface is not
specified as mandatory by the uploaded files; any interface developed
for demonstration must remain a thin way to exercise the database rather
than introduce unrelated functionality.

**Logical flow**

1.  **Actors / project operator:** Submit test inputs and run supported
    database operations.
2.  **Data access:** Execute SQL statements, views, and stored program
    calls.
3.  **Relational database:** Enforce constraints, store records, and
    execute queries, procedures, functions, and triggers.
4.  **Analysis outputs:** Return feedback records and aggregate
    summaries.
5.  **Evidence and documentation:** Capture outputs and map them to the
    project report and demonstration.

**Core conceptual entities** - **Student:** Identifies a student who may
submit feedback. - **Faculty:** Identifies the faculty member being
evaluated. - **Course/Subject:** Provides the academic context for
feedback. - **Feedback:** Records a feedback submission and references
the associated student, faculty member, and course/subject.

These are the minimum conceptual entities implied by the project topic,
not a final physical schema. Additional entities should be introduced
only if required to represent a confirmed rule or improve normalization.
Exact attributes, cardinalities, rating scale, and duplicate-submission
policy must be settled before implementation and shown in the ER
diagram.

### 3.3 Data and Database Requirements

#### 3.3.1 Database platform

The assignment recommends: - **Oracle Database with SQL Developer** for
PL/SQL-based projects; or - **MySQL Workbench** for projects implemented
using MySQL.

The project must select one RDBMS before writing database-specific
source code and use syntax supported by that platform consistently.
Since the assignment explicitly requires PL/SQL, Oracle is the most
direct fit for the PL/SQL deliverables. If MySQL is selected, equivalent
stored-program demonstrations must be written in MySQL-supported syntax
and any incompatibility with Oracle PL/SQL terminology must be clearly
documented for the instructor. This is a platform decision to confirm,
not a claim that the two dialects are interchangeable.

#### 3.3.2 ER model and relational schema

The deliverables shall: - Show entities, attributes, primary keys,
relationships, and cardinalities in an ER diagram. - Convert the ER
diagram into relational tables. - Mark primary and foreign keys
explicitly. - Identify relevant candidate/unique keys and constraints. -
Explain normalization up to 3NF. - Document deletion/update behavior for
foreign-key relationships where applicable.

#### 3.3.3 Minimum conceptual data requirements

  -----------------------------------------------------------------------
  Entity                  Purpose                 Minimum
                                                  key/relationship
                                                  expectation
  ----------------------- ----------------------- -----------------------
  Student                 Stores student identity Unique primary key
                          needed to associate
                          feedback

  Faculty                 Stores faculty identity Unique primary key

  Course/Subject          Stores the course or    Unique primary key
                          subject being evaluated

  Feedback                Stores a feedback       Unique primary key and
                          submission              foreign keys to the
                                                  relevant student,
                                                  faculty, and
                                                  course/subject
  -----------------------------------------------------------------------

The final attributes and SQL data types must be defined in the
implementation schema. The assignment does not specify exact fields,
rating scale, semester model, feedback anonymity, or uniqueness rules;
these must not be silently assumed.

#### 3.3.4 SQL and PL/SQL coverage

The implementation and report shall demonstrate all of the following:

  -----------------------------------------------------------------------
  Requirement                         Minimum evidence
  ----------------------------------- -----------------------------------
  DDL                                 Table creation and relevant
                                      constraints

  DML                                 Insert, update, and delete examples

  Retrieval queries                   At least 15 meaningful SQL
                                      retrieval queries

  Joins                               Inner, outer, and self-joins

  Aggregation                         Aggregate functions, `GROUP BY`,
                                      and `HAVING`

  Subqueries                          Relevant nested-query examples

  Set operations                      Relevant set-operation example(s)

  Views                               At least 2

  Indexes                             At least 2

  Procedures                          At least 2

  Functions                           At least 2

  Cursor program                      At least 1

  Triggers                            At least 2

  Transaction control                 Demonstrate `COMMIT`, `ROLLBACK`,
                                      and `SAVEPOINT`

  Privileges                          Demonstrate `GRANT` and `REVOKE`

  NoSQL introduction                  One use case plus simple document
                                      or key-value representation
  -----------------------------------------------------------------------

The 15 retrieval queries should be meaningfully different and
collectively cover the required query concepts. Merely repeating the
same query with different constants should not be treated as adequate
coverage.

#### 3.3.5 NoSQL demonstration

The project shall briefly explain one feedback-related scenario that
could be represented as a document or key-value record, then show a
small illustrative representation. The relational database remains the
primary system for this assignment. A separate NoSQL server or
production integration is not required by the supplied brief.

### 3.4 Detailed Design Methodologies

#### 3.4.1 Query design

Queries shall be grouped by purpose, such as basic retrieval, joins,
aggregate analysis, subqueries, set operations, and reporting. Each
query shall have a short description and a test output or expected
result.

#### 3.4.2 Stored program design

Each procedure, function, cursor-based program, and trigger shall
include: - A clear purpose tied to feedback data. - Defined inputs and
outputs, where applicable. - Handling or documentation for empty result
sets and missing identifiers. - A test scenario and recorded result. -
Comments sufficient for an evaluator to understand the logic.

#### 3.4.3 Transaction design

Transaction demonstrations shall use controlled sample changes. The
report shall state which changes are committed and which are rolled
back. Test steps should leave the database in a known state so the
remaining demonstrations can be repeated.

#### 3.4.4 Error and integrity handling

The database shall reject invalid foreign-key references and invalid
constrained values. Any stored-program exceptions that are relevant to
the demonstration shall be handled or explicitly documented. The
implementation shall not silently convert failed inserts or invalid
ratings into apparently successful submissions.

------------------------------------------------------------------------

## 4. Acceptance Criteria

The project is considered complete for the stated assignment only when
the following criteria are satisfied.

  -------------------------------------------------------------------------
  ID                      Acceptance criterion      Verification evidence
  ----------------------- ------------------------- -----------------------
  AC-01                   An ER diagram identifies  ER diagram file/image
                          the core entities,        included in submission
                          attributes, keys,
                          relationships, and
                          cardinalities.

  AC-02                   The ER model has been     Relational schema and
                          converted into relational DDL scripts
                          tables with primary and
                          foreign keys.

  AC-03                   The report demonstrates   Normalization
                          normalization through     explanation and final
                          3NF.                      schema

  AC-04                   Schema objects are        Successful schema
                          created successfully with execution and
                          suitable data types and   constraint tests
                          constraints.

  AC-05                   Sample records support    Seed/insert script and
                          the core feedback         table outputs
                          workflow and analysis.

  AC-06                   Insert, update, and       SQL statements and
                          delete operations are     before/after outputs
                          demonstrated.

  AC-07                   At least 15 meaningful    Numbered query file and
                          retrieval queries execute captured outputs
                          successfully and
                          collectively cover joins,
                          aggregates, `GROUP BY`,
                          `HAVING`, subqueries, and
                          set operations.

  AC-08                   Inner, outer, and         Query source and
                          self-joins are each       outputs
                          demonstrated where
                          appropriate to the
                          schema.

  AC-09                   At least two views are    View definitions and
                          created and tested.       test queries

  AC-10                   At least two indexes are  Index definitions and
                          created and their         schema inspection
                          intended use is
                          documented.

  AC-11                   At least two procedures   Procedure definitions,
                          execute successfully.     invocation steps, and
                                                    outputs

  AC-12                   At least two functions    Function definitions,
                          execute successfully.     invocation steps, and
                                                    outputs

  AC-13                   At least one cursor-based Source and output
                          program executes and
                          processes relevant
                          records.

  AC-14                   At least two relevant     Trigger definitions and
                          triggers are created and  test results
                          tested.

  AC-15                   `COMMIT`, `ROLLBACK`, and Transaction script and
                          `SAVEPOINT` are           before/after queries
                          demonstrated with
                          verified outcomes.

  AC-16                   `GRANT` and `REVOKE` are  Privilege statements
                          demonstrated in the       and available
                          chosen RDBMS environment. verification output

  AC-17                   One suitable NoSQL use    Report section or
                          case and a simple         separate example
                          document or key-value
                          representation are
                          included.

  AC-18                   All submitted SQL/PLSQL   Successful execution in
                          matches the chosen        the selected
                          database dialect.         environment

  AC-19                   Sample outputs are        Output screenshots or
                          captured and match the    exported results
                          submitted scripts and
                          data.

  AC-20                   The submission contains   Submission checklist
                          the ER diagram,
                          relational schema,
                          SQL/PLSQL source, sample
                          outputs, and a short
                          demonstration.

  AC-21                   The report follows the    Completed report
                          university's prescribed   structure
                          section sequence for
                          application-development
                          projects.
  -------------------------------------------------------------------------

------------------------------------------------------------------------

## 5. Testing Requirements

Testing shall be performed against the actual database implementation,
not only by reviewing source code.

### 5.1 Schema and constraint tests

-   Verify that every required table is created successfully.
-   Verify primary-key uniqueness.
-   Verify that foreign keys reject references to nonexistent students,
    faculty members, or courses.
-   Verify that mandatory fields cannot be left null.
-   Verify that rating constraints reject values outside the selected
    rating scale, if a numeric scale is used.

### 5.2 CRUD tests

-   Insert valid sample records.
-   Update a selected record and confirm the changed value.
-   Delete an appropriate test record and confirm the result.
-   Check that the operation does not violate referential integrity.

### 5.3 Query tests

-   Execute all retrieval queries against the documented sample data.
-   Verify inner, outer, and self-join behavior.
-   Verify aggregate results against the underlying rows.
-   Verify `GROUP BY` and `HAVING` filtering.
-   Verify subquery and set-operation results.
-   Confirm that empty or unmatched cases behave as documented.

### 5.4 Database object tests

-   Query each view and verify its output.
-   Confirm that the indexes exist after creation.
-   Invoke each procedure and function using documented test inputs.
-   Execute the cursor-based program and inspect its processing output.
-   Trigger each trigger through the corresponding insert/update/delete
    event and verify the documented effect.

### 5.5 Transaction and privilege tests

-   Verify committed changes persist.
-   Verify rolled-back changes do not persist.
-   Verify savepoint behavior using the selected RDBMS's supported
    syntax.
-   Demonstrate the effect of granted and revoked privileges where the
    environment allows it.

### 5.6 Evidence requirements

For each test, record the test identifier, purpose, SQL/PLSQL operation,
expected outcome, actual outcome, and screenshot or output evidence.
Failed tests must be resolved or explicitly identified as unresolved;
they must not be represented as successful.

------------------------------------------------------------------------

## 6. Expected Deliverables

The final project submission shall include the following items,
consistent with the RDBMS assignment and the university report-format
document:

1.  **Project report** arranged in the prescribed sequence:
    -   Cover page

    -   Abstract

    -   Table of contents with page numbers

    -   List of figures, if any

    -   List of tables, if any

    -   1.  Introduction

        -   1.1 Scope of the Work
        -   1.2 Product Scenarios

    -   2.  Requirement Analysis

        -   2.1 Functional Requirements
        -   2.2 Non-functional Requirements
        -   2.3 Use Case Scenarios
        -   2.4 Other Software Engineering Methodologies, as applicable

    -   3.  System Design

        -   3.1 Design Goals
        -   3.2 System Architecture
        -   3.3 Detailed Design Methodologies, as applicable

    -   4.  Conclusion

    -   5.  References / Appendix, optional
2.  **ER diagram** showing the database entities and relationships.
3.  **Relational schema** with primary keys, foreign keys, and relevant
    constraints.
4.  **Normalization documentation** demonstrating 1NF, 2NF, and 3NF as
    applicable to the design.
5.  **SQL/PLSQL source files** for schema creation, sample data,
    queries, views, indexes, procedures, functions, cursor-based
    program, triggers, transaction demonstrations, and privilege
    demonstrations.
6.  **Sample outputs** for the required queries and database programs.
7.  **NoSQL example** showing one appropriate use case and simple
    document or key-value representation.
8.  **Testing evidence** with test cases and recorded results.
9.  **Short project demonstration** showing the database and required
    concepts working.

### 6.1 Title-page requirements

The university format specifies a title page containing: - "A PROJECT
REPORT on" - Project title in bold, 24 pt - Submission to Manipal
University Jaipur and the partial-fulfilment statement for the B.Tech
Computer Science and Engineering degree - Academic year - Candidate
name(s) and registration number(s) - University logo at the dimensions
indicated in the template - Supervisor designation/name - Department of
Artificial Intelligence and Machine Learning, Manipal University Jaipur,
Jaipur, Rajasthan

The actual candidate registration number, supervisor name/designation,
and academic-year text must be supplied by the student; this PRD does
not invent them.

------------------------------------------------------------------------

## 7. Assumptions, Open Decisions, and Constraints

The uploaded files specify the topic and common RDBMS requirements but
do not define the following project-specific details. They must be
confirmed with the instructor or explicitly documented as implementation
assumptions before coding.

1.  **Database platform:** Oracle Database/SQL Developer or MySQL
    Workbench. Oracle is the direct fit for PL/SQL wording; MySQL uses a
    different stored-program dialect.
2.  **Rating scale:** The valid range and whether ratings are numeric,
    categorical, or multi-criteria.
3.  **Feedback fields:** Whether written comments, separate criteria
    ratings, or a submission date are required.
4.  **Submission rules:** Whether one student may submit multiple
    feedback records for the same faculty/course combination.
5.  **Anonymity and visibility:** Whether student identity is visible in
    feedback reports. The assignment does not define a confidentiality
    policy.
6.  **Academic context:** Whether semester, department, section, or
    academic year must be modelled. Add such attributes only if required
    to support confirmed use cases.
7.  **Interface expectation:** Whether the evaluator expects only
    database scripts and a demonstration or also a user interface. The
    assignment's common requirements focus on database artefacts and do
    not explicitly require a web or mobile application.
8.  **Privilege testing:** The permissions available to the student in
    the selected database environment may affect how `GRANT` and
    `REVOKE` can be demonstrated.

### Constraints

-   All mandatory requirements in the uploaded RDBMS project assignment
    must be met.
-   The database syntax must match the selected RDBMS.
-   The solution must remain focused on student feedback and faculty
    performance analysis.
-   The report must follow the provided university project-report
    structure.
-   No real student personal information or genuine confidential
    feedback should be used in demonstration data.

------------------------------------------------------------------------

## 8. References

1.  **RDBMS project Report Format.docx**, provided assignment reference.
    Defines the report sequence and title-page format for
    application-development projects.
2.  **Lab Project(1).docx**, provided RDBMS lab project assignment.
    Lists "Student Feedback and Faculty Performance Analysis System" as
    project title 30, identifies its key concepts as relational
    modelling, aggregate queries, subqueries, views, and NoSQL
    introduction, and specifies common project requirements and
    submission artefacts.

------------------------------------------------------------------------

## 9. Definition of Done

The PRD is satisfied when the implementation: - covers every mandatory
RDBMS assignment requirement listed in this document; - uses a
documented, normalized relational design; - provides executable
SQL/PLSQL source in the chosen database dialect; - includes reproducible
sample data, tests, and outputs; - includes the required ER diagram,
relational schema, NoSQL example, report, and demonstration; and - does
not claim completion for any feature or test that has not actually been
implemented and verified.

---

# Addendum: Finalized Web Application Requirements and Project Decisions

This addendum resolves the open design choices with practical, explicit defaults so the project can be implemented as a complete working website while preserving the mandatory RDBMS assignment requirements. These defaults are proposed implementation decisions, not details stated by the uploaded assignment. If the instructor has specified a different database or rule, the instructor's direction takes precedence.

## 10. Confirmed Implementation Direction

### 10.1 Deliver a complete working website

The project shall be a functional web application backed by a relational database, not only a collection of SQL scripts or static UI mockups. The website must connect to the database through a server-side backend. Database credentials must never be exposed in frontend code.

The application must provide a usable interface for the core feedback workflow, role-specific access, faculty feedback analysis, and administrative data management. The required SQL/PLSQL artefacts remain independently deliverable and must not be replaced by frontend-only calculations.

### 10.2 Recommended database choice

**Recommended for the assignment's explicit PL/SQL requirements: Oracle Database with SQL Developer.** The assignment itself recommends Oracle Database with SQL Developer for PL/SQL-based projects. If Oracle is unavailable or the instructor explicitly requires MySQL, use MySQL Workbench and document the equivalent MySQL stored-program implementation; do not label MySQL procedures as Oracle PL/SQL.

The implementation must select one database platform before development and use one consistent SQL dialect throughout the schema, scripts, tests, and report.

### 10.3 Proposed website architecture

Use a conventional three-layer architecture:

1. **Frontend:** Responsive web interface for sign-in, dashboards, feedback submission, feedback history where permitted, and analysis screens.
2. **Backend/API:** Server-side validation, authentication/session handling, authorization, and database access.
3. **Relational database:** Normalized tables, constraints, views, indexes, stored procedures/functions, cursor program, triggers, and transaction/privilege demonstrations.

The specific frontend and backend frameworks may be selected by the implementation team, provided they are compatible with the selected database, maintainable, and documented. The database must be accessed from the backend only.

## 11. Resolved Project Rules and Data Decisions

The following defaults make the system testable. They should be recorded in the final report as project assumptions unless the instructor provides different rules.

### 11.1 Rating scale and criteria

- Use a **1â€“5 integer rating scale**, where 1 means very poor and 5 means excellent.
- Enforce the permitted range with a database constraint and server-side validation.
- A feedback submission shall contain ratings for these four criteria: **Subject Knowledge, Clarity of Explanation, Engagement with Students, and Punctuality/Preparedness**.
- Each criterion rating is mandatory.
- An optional written comment may be provided, with a documented maximum length (recommended: 500 characters).
- Calculate the submission's overall rating as the arithmetic mean of the four criterion ratings. Store criterion ratings as source data; avoid storing a redundant overall value unless there is a documented consistency strategy.

### 11.2 Feedback submission rules

- A student may submit **one feedback response per faculty member, course/subject, and academic term**.
- A database uniqueness rule shall prevent duplicate submissions for that combination.
- If editing is allowed, a student may update their own existing response while the feedback window is open; updates must not create a duplicate response.
- Feedback submission shall require an existing student, faculty member, course/subject, and academic term.
- Feedback may only be submitted for a faculty/course assignment that is valid in the selected term.
- The application shall display clear success or validation messages.
- A failed submission shall not leave partial records in the database.

### 11.3 Academic term

Represent the academic period explicitly using an **AcademicTerm** entity/table with a unique identifier and fields such as term name, academic year, start date, end date, and feedback-window status. Use the term in feedback and faculty-course assignment records so reports can be filtered by term.

The feedback window shall be open for submissions only when the term/configuration permits it. The application and database operations must prevent submissions outside the allowed window. If database-level enforcement requires a trigger or stored procedure for the chosen database, document and test that mechanism.

### 11.4 Anonymity and visibility

- Feedback shall be **confidential in the user interface**: students may view and edit their own submission when permitted, but students and faculty shall not see another student's identity attached to individual feedback.
- Faculty shall see aggregate results only after a minimum of **five valid submissions** exist for the relevant faculty/course/term grouping. Below this threshold, show â€œInsufficient responsesâ€ rather than the aggregate breakdown.
- The coordinator/admin role may access individual feedback records for legitimate system administration and evaluation, but the UI should avoid displaying student identity in routine analysis screens.
- Store the student foreign key to enforce one-response rules and support permitted self-service editing. Do not claim the database is technically anonymous; it is confidential/pseudonymous because the record remains linked to a student.
- Use fictional sample data only. Do not include real student comments or sensitive personal information in demonstrations.

These are proposed privacy defaults for a student project, not policies quoted from the uploaded assignment. They should be changed if the instructor gives a different rule.

### 11.5 Faculty performance interpretation

- Faculty performance reports shall show the average ratings by criterion, overall average, and number of valid responses.
- Reports may compare faculty/course/term aggregates but must not present a score as a complete or objective measure of teaching quality.
- Sort/rank results only when explicitly requested in the interface or query and always show response count and the applicable term.
- Do not calculate an aggregate for a group with fewer than five valid submissions in faculty-facing views.
- Admin/coordinator reports may include low-count results for project evaluation, with an explicit label that the result is below the normal reporting threshold.

## 12. Web Application Functional Requirements

These requirements supplement FR-01 through FR-22 and are mandatory for the full website deliverable.

### FR-WEB-01 â€” Landing page
Provide a clear landing page explaining the purpose of the Student Feedback and Faculty Performance Analysis System and presenting a sign-in action.

### FR-WEB-02 â€” Authentication
Provide sign-in and sign-out. Authenticate users against stored user records using securely hashed passwords. Do not store plaintext passwords. Use server-side sessions or an equivalent secure authentication mechanism. The website shall show a clear error for invalid credentials without revealing whether a username or password alone was incorrect.

### FR-WEB-03 â€” Role-based access
Support these roles:
- **Student:** Submit feedback for eligible faculty/course/term combinations and view permitted personal submission status/history.
- **Faculty:** View aggregate feedback summaries for their assigned courses/terms when the minimum response threshold is met.
- **Coordinator:** Manage academic terms, faculty-course assignments, and review aggregate reports.
- **Administrator:** Manage user records and core reference data, configure system settings, and run administrative functions.

The website must enforce permissions in the backend/API, not merely hide buttons in the frontend. Unauthorized requests shall return an appropriate denial response and must not expose protected data.

### FR-WEB-04 â€” Student dashboard
Show the student's available feedback tasks, submission status, and relevant course/faculty/term details. Prevent feedback submission for ineligible assignments, closed terms, or already-submitted combinations unless an allowed edit workflow applies.

### FR-WEB-05 â€” Feedback form
Provide a form with the four required 1â€“5 criterion ratings and an optional comment. Validate required values and rating ranges in both frontend and backend. Show a review/confirmation state before final submission where practical. Persist the submission through the backend into the relational database.

### FR-WEB-06 â€” Submission confirmation and editing
After successful submission, display confirmation and update the submission status. If editing is permitted and the feedback window remains open, allow the student to update the existing response. The database uniqueness rule must continue to prevent duplicates.

### FR-WEB-07 â€” Faculty dashboard
Display permitted aggregate results, including response count, overall average, criterion averages, and term/course filters. Hide aggregate details below the five-response threshold and display an explanatory message instead.

### FR-WEB-08 â€” Coordinator dashboard
Allow authorized coordinators to manage academic terms and faculty-course assignments, inspect aggregate analysis, and identify whether response counts meet reporting thresholds.

### FR-WEB-09 â€” Administrator data management
Provide protected management screens for the reference records needed by the system: students, faculty, courses/subjects, academic terms, faculty-course assignments, and user roles. Prevent deletion or modification that would leave invalid references or corrupt existing feedback.

### FR-WEB-10 â€” Feedback analytics
Provide aggregate tables and at least one clear visual summary (for example, a criterion-average bar chart) based on backend/database results. Charts must reflect actual query results and show the relevant course/term and response count. Do not hard-code analytics values.

### FR-WEB-11 â€” Search and filtering
Allow permitted users to filter reports by faculty, course/subject, and academic term. Filters must be validated by the backend and implemented using safe parameterized database operations.

### FR-WEB-12 â€” Error, empty, and loading states
Provide user-friendly loading, empty, validation, database-failure, and permission-denied states. A failed API or database request must not be presented as successful.

### FR-WEB-13 â€” Responsive interface
The website shall remain usable on common desktop, tablet, and mobile viewport widths. Forms, tables, navigation, and dashboard cards must not require horizontal scrolling for the main workflow on a typical mobile viewport, except where a wide data table genuinely requires it and an accessible alternative is provided.

### FR-WEB-14 â€” API and server-side validation
All write operations must be validated on the server. Use parameterized queries or safe database bindings. Never construct SQL by concatenating untrusted user input. The backend shall return appropriate status codes and avoid exposing stack traces, credentials, or internal SQL errors to end users.

### FR-WEB-15 â€” Audit-relevant events
At minimum, document and test the system's behavior for feedback creation and updates. If an audit table is added, keep it scoped to feedback changes and essential administrative actions; do not introduce unrelated event tracking.

## 13. Expanded Logical Data Model

The following conceptual entities are recommended to support the resolved website workflows. Exact physical column names and data types must match the selected RDBMS.

| Entity | Purpose and key relationships |
|---|---|
| UserAccount | Authentication identity, password hash, role reference, account status. |
| Student | Student-specific profile linked to a user account. |
| Faculty | Faculty-specific profile linked to a user account. |
| Course | Course/subject reference data. |
| AcademicTerm | Academic year/term and feedback-window dates/status. |
| FacultyCourseAssignment | Associates a faculty member with a course for a specific term. |
| Feedback | One student's response for one faculty-course assignment, with timestamp and optional comment. |
| FeedbackRating | Stores the four criterion ratings for a feedback response, or an equivalent normalized rating structure. |
| Role | Defines the permitted application role names, if roles are modeled relationally. |

### 13.1 Relationship and integrity expectations

- A user account has one assigned application role under the proposed simple role model.
- A student profile and a faculty profile each link to a user account; enforce uniqueness where appropriate.
- A faculty-course assignment references one faculty member, one course, and one academic term.
- A feedback record references one student and one valid faculty-course assignment.
- A feedback record has exactly one rating for each required criterion, or the equivalent four non-null rating columns if the design chooses that representation.
- A unique constraint prevents duplicate feedback by the same student for the same faculty-course assignment.
- Use `CHECK` constraints for ratings 1â€“5 where supported by the selected database.
- Use suitable foreign-key deletion rules. Avoid cascading deletion of feedback history by default; prefer restricting deletion or using a documented archival strategy.
- Normalize user identity, student/faculty profiles, course details, term details, and feedback data to 3NF. If a design stores the four ratings in separate columns, document why that representation still satisfies the chosen normalization analysis.

## 14. Security, Privacy, and Reliability Requirements

- Passwords must be stored using a modern password-hashing algorithm supported by the chosen backend framework; plaintext and reversible password storage are prohibited.
- Database credentials and session secrets must be held in environment configuration and excluded from version control.
- Authentication state and authorization checks must be performed server-side.
- Use parameterized SQL/database bindings for all user-supplied values.
- Validate and normalize user input on the server; frontend validation is supplemental.
- Apply least-privilege database access for the running application. Use a separate administrative account for schema changes and privilege demonstrations when feasible.
- Do not expose raw database errors, password hashes, session tokens, or student identity in faculty aggregate views.
- Protect state-changing requests against cross-site request forgery where applicable to the selected session/authentication architecture.
- Use secure cookie settings appropriate to the local or deployed environment.
- Include a logout flow that invalidates the session.
- Use fictional test accounts and sample data in the submitted demonstration.
- Document limitations of the local academic demonstration; do not claim a production security audit unless one has been performed.

## 15. Additional Acceptance Criteria for the Website

| ID | Acceptance criterion | Verification |
|---|---|---|
| AC-WEB-01 | The website starts using documented setup steps and connects to the selected relational database. | Clean-start checklist and successful health/database check |
| AC-WEB-02 | A user can sign in and sign out using seeded demo accounts. | Manual test for each role |
| AC-WEB-03 | Each role sees only its authorized screens and data. | Role-by-role permission tests, including direct API requests |
| AC-WEB-04 | A student can submit valid feedback for an eligible assignment. | Database record and confirmation screen |
| AC-WEB-05 | Invalid ratings, missing required fields, closed terms, and ineligible assignments are rejected. | Validation tests in UI, API, and database where applicable |
| AC-WEB-06 | Duplicate feedback for the same student/faculty-course-term assignment is rejected or routed to the permitted edit workflow. | Duplicate-submission test and unique constraint verification |
| AC-WEB-07 | A student cannot view another student's individual feedback identity or content through the UI/API. | Authorization and data-leakage tests |
| AC-WEB-08 | Faculty analytics show aggregate values and response counts only when the threshold is met. | Test below and at/above five responses |
| AC-WEB-09 | Coordinator/admin can manage the reference data allowed for their role without breaking foreign-key integrity. | CRUD and referential-integrity tests |
| AC-WEB-10 | Dashboard metrics and charts are generated from real database/API results. | Compare displayed values with direct SQL query results |
| AC-WEB-11 | Main workflows work at desktop and mobile viewport sizes. | Responsive UI test checklist |
| AC-WEB-12 | API failures, empty data, invalid inputs, and unauthorized requests display safe and understandable outcomes. | Negative-path tests |
| AC-WEB-13 | The mandatory RDBMS deliverables from AC-01 through AC-21 in the main PRD remain satisfied. | Database deliverable checklist |
| AC-WEB-14 | The project can be set up by another student using the README, environment example, schema scripts, seed data, and run instructions. | Clean setup on a fresh environment where practical |

## 16. Website Testing Plan

In addition to the database tests in Section 5, test the website as follows:

1. **Authentication:** Valid credentials, invalid credentials, logout, inactive account, and session expiration where implemented.
2. **Authorization:** Attempt to access each protected screen and API endpoint using every role; verify that unauthorized access is denied by the backend.
3. **Feedback workflow:** Submit a valid response, attempt an invalid rating, attempt a duplicate, attempt submission outside the feedback window, and test permitted editing.
4. **Privacy:** Verify that students cannot access other students' feedback; verify that faculty see only permitted aggregates and that low-count results are suppressed.
5. **Analytics correctness:** Compare website averages and counts with independently executed SQL queries over the same test data.
6. **CRUD and referential integrity:** Create, update, and delete permitted reference records; verify invalid deletions are rejected or handled according to the documented policy.
7. **Error handling:** Test API unavailable, database unavailable, empty results, malformed input, and expired/invalid session.
8. **Responsive behavior:** Test sign-in, feedback form, dashboards, tables, filters, and charts at desktop, tablet, and mobile widths.
9. **Regression:** Re-run the required SQL/PLSQL tests after schema or backend changes to ensure website development has not broken the assignment requirements.

## 17. Final Submission Package and Demonstration Checklist

The project should be delivered as a reproducible package containing:

- `PRD.md` â€” this specification.
- `README.md` â€” prerequisites, database setup, environment configuration, seed instructions, run commands, demo accounts, and troubleshooting.
- `.env.example` â€” variable names and safe placeholders only; no real passwords or secrets.
- Database schema/DDL scripts and sample-data seed scripts.
- At least 15 retrieval queries, clearly numbered and grouped by concept.
- SQL/PLSQL source for the required views, indexes, procedures, functions, cursor program, triggers, transaction tests, and privilege demonstrations.
- ER diagram and relational schema.
- Normalization explanation up to 3NF.
- Website frontend and backend source code.
- Test cases, sample SQL outputs, and screenshots of the working website.
- NoSQL use-case example.
- Project report following the university's prescribed section order.
- Short demonstration script or checklist.

### Suggested demonstration order

1. Start the database and website using the README instructions.
2. Sign in as a student and submit valid feedback.
3. Demonstrate validation and duplicate-submission prevention.
4. Sign in as faculty and show aggregate analysis, including the minimum-response rule.
5. Sign in as coordinator/admin and demonstrate reference-data management.
6. Run selected SQL queries, views, indexes, procedures, functions, cursor program, and triggers.
7. Demonstrate `COMMIT`, `ROLLBACK`, `SAVEPOINT`, `GRANT`, and `REVOKE`.
8. Show the ER diagram, 3NF explanation, NoSQL example, and captured outputs.

**Full-marks note:** This PRD is designed to cover every explicit requirement in the supplied assignment and adds a coherent website specification. A high score still depends on implementing the requirements correctly, verifying every test, following any instructor-specific rules, and submitting the report and evidence in the required format; no document can guarantee a particular mark.

---

# Demo-First Implementation Profile (Priority for Coding)

## 18. Primary Goal: A Reliable, Repeatable Academic Demonstration

The primary delivery goal is to let the student demonstrate the project to the instructor in a short, controlled session, potentially one or two times. **Do not build an unnecessarily large production system.** Build the smallest complete, polished, dependable website that demonstrates the required project workflow and the RDBMS assignment criteria.

Prioritize reliability, easy setup, seeded demonstration data, and predictable outcomes over scale, advanced integrations, elaborate infrastructure, or features that are not needed for the demonstration.

This profile does **not** permit faking database behavior or omitting mandatory assignment deliverables. All demonstrated records, dashboard metrics, analytics, and database-program outputs must come from the working database or from explicitly labeled illustrative data used only for the NoSQL example.

### 18.1 Build priorities

**P0 â€” Must work for the demonstration**
1. The database can be created from the supplied setup scripts.
2. Seed scripts create consistent fictional demo users, faculty, students, courses, terms, assignments, and feedback.
3. The website starts reliably using a short README procedure.
4. Sign-in works for the four demo roles: Student, Faculty, Coordinator, and Administrator.
5. A student can submit valid feedback and see a clear confirmation.
6. Invalid ratings and duplicate submissions are rejected or handled by the defined edit rule.
7. Faculty can view real aggregate results, including response counts and criterion averages, with the minimum-response rule enforced.
8. Coordinator/admin can perform the limited reference-data operations needed to demonstrate the project.
9. Required SQL artefacts can be executed and shown: at least 15 retrieval queries, two views, two indexes, two procedures, two functions, one cursor-based program, two triggers, transaction control, privileges, and a NoSQL representation.
10. The report, ER diagram, relational schema, sample outputs, and short demonstration checklist are present.

**P1 â€” Add if it can be completed and tested without risking P0**
- Polished dashboard layout and charts.
- Search and filtering by faculty, course, and term.
- Clear empty, loading, and error states.
- Responsive styling for a laptop and common mobile viewport.

**P2 â€” Do not implement unless specifically required by the instructor**
- Cloud deployment or public hosting.
- Email/SMS notifications.
- Real university SSO or integration with campus systems.
- Machine-learning predictions or automated faculty ranking.
- Complex audit infrastructure, multi-campus support, microservices, container orchestration, or elaborate analytics.
- Features that do not help demonstrate the assigned feedback workflow or mandatory RDBMS concepts.

### 18.2 Keep the architecture simple

Use one frontend, one backend/API, and one relational database. Prefer a straightforward, documented project structure and a single local development command where practical. Avoid unnecessary services or multiple databases.

Select the database platform once and make every script compatible with it. Because the assignment explicitly names PL/SQL, prefer Oracle Database with SQL Developer if available. If the student uses MySQL, implement and label the corresponding MySQL stored programs correctly and confirm that this is acceptable to the instructor.

Do not add a separate NoSQL server merely to satisfy the introductory NoSQL requirement; a documented example document or key-value representation is sufficient unless the instructor says otherwise.

### 18.3 Demo data and reset strategy

- Include a deterministic seed script that creates fictional records and can be rerun safely using a documented reset/reseed procedure.
- Provide demo accounts for each role and document their development-only passwords in the private local README or demo guide. Do not use real passwords or commit real secrets.
- Ensure there are enough seeded feedback submissions for at least one faculty/course/term group to meet the five-response analytics threshold and at least one group below the threshold, so both behaviors can be demonstrated.
- Include one eligible student feedback task that has not yet been submitted, allowing the student workflow to be shown live.
- Ensure seeded data produces stable, easy-to-explain counts and averages.
- Keep destructive reset commands clearly labeled and separate from ordinary startup commands.
- Seed scripts must not create duplicate records when rerun as documented.

### 18.4 Suggested two-pass demonstration

**Pass 1 â€” Main application workflow**
1. Start the database and application using the README.
2. Sign in as a student.
3. Open an eligible course/faculty/term feedback form and submit ratings.
4. Show the success message and the resulting record or submission status.
5. Sign in as faculty and show aggregate feedback results, response counts, criterion averages, and the low-response suppression message for the appropriate test group.
6. Sign in as coordinator/admin and show one relevant reference-data operation or report filter.

**Pass 2 â€” RDBMS evidence**
1. Open the ER diagram and explain primary keys, foreign keys, relationships, and 3NF.
2. Run a curated selection of retrieval queries that demonstrates joins, aggregate functions, `GROUP BY`, `HAVING`, subqueries, and set operations. Keep the full set of at least 15 queries available for inspection.
3. Demonstrate the two views and two indexes.
4. Invoke the two procedures and two functions.
5. Run the cursor-based program and trigger test statements.
6. Demonstrate `COMMIT`, `ROLLBACK`, and `SAVEPOINT` with before-and-after queries.
7. Show `GRANT` and `REVOKE` statements and their verifiable effect where permissions allow.
8. Show the NoSQL example, captured outputs, and report checklist.

### 18.5 Demonstration reliability requirements

- The app must not depend on a public network connection for its core local demo, except for any explicitly documented external dependency.
- Provide clear startup, shutdown, seed, and troubleshooting instructions.
- Add a simple health check or equivalent verification that confirms the backend is running and the database connection is available.
- Do not claim the system is ready if the backend cannot connect to the database.
- Avoid relying on live external APIs or unpredictable third-party services.
- Test the complete demonstration sequence from a clean or documented reset state before submission.
- Keep a set of screenshots/output captures as backup evidence, but do not use screenshots as a substitute for a live working demonstration.
- Do not hard-code dashboard metrics or fake successful database operations.
- Do not spend time implementing unrequested production-scale functionality before all P0 requirements pass.

### 18.6 Final demo-focused definition of done

The implementation is ready for instructor demonstration when:
- a fresh setup can be completed by following the README;
- all four demo roles can sign in and are restricted appropriately;
- the student feedback flow works end-to-end against the relational database;
- analytics reflect actual stored data and both threshold cases can be shown;
- mandatory SQL/PLSQL and transaction/privilege demonstrations execute in the selected dialect;
- the report, ER diagram, normalized schema, source scripts, and sample outputs are ready;
- the full demonstration has been rehearsed twice without an unresolved blocking error.

A small, correct, well-tested application is preferred over a large application with unfinished features. This is a demo-focused scope, not permission to omit or misrepresent the assignment's mandatory requirements.
