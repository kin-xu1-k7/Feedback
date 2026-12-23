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
