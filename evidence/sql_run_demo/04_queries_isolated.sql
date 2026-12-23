
USE feedback_demo_lab;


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


-- Query 13: Five most recent responses with privacy-preserving comment status.

SELECT
    feedback_id,
    submitted_at,
    CASE
        WHEN comment IS NULL OR comment = '' THEN '(no comment)'
        ELSE '[comment omitted]'
    END AS comment_status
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


-- Query 18: Label assignment analytics availability with CASE.
-- Results remain suppressed below the five-response threshold.

SELECT
    assignment_id,
    course_code,
    faculty,
    response_count,
    CASE
        WHEN response_count >= 5 THEN 'AVAILABLE'
        ELSE 'SUPPRESSED'
    END AS analytics_status
FROM v_assignment_summary
ORDER BY assignment_id;
