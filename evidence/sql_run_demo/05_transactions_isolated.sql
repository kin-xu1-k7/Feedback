
USE feedback_demo_lab;

-- Run each block separately in a session.
-- The final committed transaction is intentionally isolated.

-- ROLLBACK check: restore original term label.
START TRANSACTION;

UPDATE academic_term
SET term_name = 'Temporary rollback'
WHERE term_id = 1;

SELECT term_name
FROM academic_term
WHERE term_id = 1;

ROLLBACK;

SELECT term_name
FROM academic_term
WHERE term_id = 1;


-- SAVEPOINT check.
START TRANSACTION;

UPDATE course
SET title = 'Temporary title'
WHERE course_id = 1;

SAVEPOINT before_second_change;

UPDATE course
SET title = 'Discard this title'
WHERE course_id = 1;

ROLLBACK TO SAVEPOINT before_second_change;

SELECT title
FROM course
WHERE course_id = 1;

ROLLBACK;


-- COMMIT check using a disposable row.
-- Inspect the committed result, then remove it during reset.

DELETE FROM course
WHERE course_code = 'DEMO-COMMIT';

START TRANSACTION;

INSERT INTO course (
    course_code,
    title,
    department
)
VALUES (
    'DEMO-COMMIT',
    'Commit demonstration',
    'Computer Science'
);

COMMIT;

SELECT course_code, title
FROM course
WHERE course_code = 'DEMO-COMMIT';
