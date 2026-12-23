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
