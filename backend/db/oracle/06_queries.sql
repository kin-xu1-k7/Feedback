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
