
CREATE DATABASE IF NOT EXISTS feedback_demo
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE feedback_demo;

SET FOREIGN_KEY_CHECKS = 0;

DROP VIEW IF EXISTS v_faculty_summary;
DROP VIEW IF EXISTS v_assignment_summary;

DROP TABLE IF EXISTS
    feedback_audit,
    feedback_rating,
    feedback,
    faculty_course,
    academic_term,
    course,
    faculty,
    student,
    user_account,
    app_role;

SET FOREIGN_KEY_CHECKS = 1;


-- 1. Role and user tables

CREATE TABLE app_role (
    role_id TINYINT PRIMARY KEY,
    role_name VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE user_account (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    role_id TINYINT NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    password_hash VARCHAR(200) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (role_id)
        REFERENCES app_role(role_id)
        ON DELETE RESTRICT
);


-- 2. Student, faculty and course tables

CREATE TABLE student (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    student_code VARCHAR(20) UNIQUE NOT NULL,
    program VARCHAR(80) NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
        ON DELETE RESTRICT
);

CREATE TABLE faculty (
    faculty_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    faculty_code VARCHAR(20) UNIQUE NOT NULL,
    department VARCHAR(80) NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
        ON DELETE RESTRICT
);

CREATE TABLE course (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(120) NOT NULL,
    department VARCHAR(80) NOT NULL
);


-- 3. Academic term and faculty assignments

CREATE TABLE academic_term (
    term_id INT AUTO_INCREMENT PRIMARY KEY,
    term_name VARCHAR(40) NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    feedback_opens DATE NOT NULL,
    feedback_closes DATE NOT NULL,

    CHECK (starts_on < ends_on),
    CHECK (feedback_opens <= feedback_closes)
);

CREATE TABLE faculty_course (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NOT NULL,
    course_id INT NOT NULL,
    term_id INT NOT NULL,

    UNIQUE (faculty_id, course_id, term_id),

    FOREIGN KEY (faculty_id)
        REFERENCES faculty(faculty_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (course_id)
        REFERENCES course(course_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (term_id)
        REFERENCES academic_term(term_id)
        ON DELETE RESTRICT
);


-- 4. Feedback, ratings and audit tables

CREATE TABLE feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    assignment_id INT NOT NULL,
    comment VARCHAR(500),
    submitted_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    UNIQUE (student_id, assignment_id),

    FOREIGN KEY (student_id)
        REFERENCES student(student_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (assignment_id)
        REFERENCES faculty_course(assignment_id)
        ON DELETE RESTRICT
);

CREATE TABLE feedback_rating (
    feedback_id INT NOT NULL,

    criterion ENUM(
        'clarity',
        'engagement',
        'preparedness',
        'helpfulness'
    ) NOT NULL,

    rating TINYINT NOT NULL
        CHECK (rating BETWEEN 1 AND 5),

    PRIMARY KEY (feedback_id, criterion),

    FOREIGN KEY (feedback_id)
        REFERENCES feedback(feedback_id)
        ON DELETE RESTRICT
);

CREATE TABLE feedback_audit (
    audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    feedback_id INT NOT NULL,

    action_type ENUM(
        'INSERT',
        'UPDATE'
    ) NOT NULL,

    changed_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);


-- 5. Indexes

CREATE INDEX ix_assignment_term_course
    ON faculty_course (
        term_id,
        course_id,
        faculty_id
    );

CREATE INDEX ix_feedback_assignment
    ON feedback (
        assignment_id,
        submitted_at
    );


-- 6. Assignment summary view

CREATE VIEW v_assignment_summary AS
SELECT
    a.assignment_id,
    f.faculty_id,
    u.display_name AS faculty,
    c.course_id,
    c.course_code,
    c.title AS course,
    t.term_id,
    t.term_name,
    COUNT(DISTINCT fb.feedback_id) AS response_count,
    ROUND(AVG(fr.rating), 2) AS overall_average

FROM faculty_course AS a

JOIN faculty AS f
    ON f.faculty_id = a.faculty_id

JOIN user_account AS u
    ON u.user_id = f.user_id

JOIN course AS c
    ON c.course_id = a.course_id

JOIN academic_term AS t
    ON t.term_id = a.term_id

LEFT JOIN feedback AS fb
    ON fb.assignment_id = a.assignment_id

LEFT JOIN feedback_rating AS fr
    ON fr.feedback_id = fb.feedback_id

GROUP BY
    a.assignment_id,
    f.faculty_id,
    u.display_name,
    c.course_id,
    c.course_code,
    c.title,
    t.term_id,
    t.term_name;


-- 7. Faculty summary view

CREATE VIEW v_faculty_summary AS
SELECT
    faculty_id,
    faculty,
    SUM(response_count) AS response_count,
    ROUND(AVG(overall_average), 2) AS overall_average

FROM v_assignment_summary

GROUP BY
    faculty_id,
    faculty;


-- 8. Remove existing triggers and routines

DROP TRIGGER IF EXISTS trg_feedback_audit_insert;
DROP TRIGGER IF EXISTS trg_feedback_audit_update;
DROP TRIGGER IF EXISTS trg_feedback_date_insert;

DROP PROCEDURE IF EXISTS sp_assignment_summary;
DROP PROCEDURE IF EXISTS sp_course_summary;

DROP FUNCTION IF EXISTS fn_feedback_count;
DROP FUNCTION IF EXISTS fn_criterion_average;


-- 9. Feedback audit triggers

DELIMITER $$

CREATE TRIGGER trg_feedback_audit_insert
AFTER INSERT ON feedback
FOR EACH ROW
BEGIN
    INSERT INTO feedback_audit (
        feedback_id,
        action_type
    )
    VALUES (
        NEW.feedback_id,
        'INSERT'
    );
END$$


CREATE TRIGGER trg_feedback_audit_update
AFTER UPDATE ON feedback
FOR EACH ROW
BEGIN
    INSERT INTO feedback_audit (
        feedback_id,
        action_type
    )
    VALUES (
        NEW.feedback_id,
        'UPDATE'
    );
END$$


-- 10. Feedback submission date validation

CREATE TRIGGER trg_feedback_date_insert
BEFORE INSERT ON feedback
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM faculty_course AS a

        JOIN academic_term AS t
            ON t.term_id = a.term_id

        WHERE a.assignment_id = NEW.assignment_id
          AND DATE(NEW.submitted_at)
              BETWEEN t.feedback_opens
              AND t.feedback_closes
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback window is closed';
    END IF;
END$$


-- 11. Assignment summary procedure

CREATE PROCEDURE sp_assignment_summary (
    IN p_assignment INT
)
BEGIN
    SELECT
        criterion,
        COUNT(*) AS rating_count,
        ROUND(AVG(rating), 2) AS average_rating

    FROM feedback_rating AS r

    JOIN feedback AS f
        ON f.feedback_id = r.feedback_id

    WHERE f.assignment_id = p_assignment

    GROUP BY criterion
    ORDER BY criterion;
END$$


-- 12. Course summary procedure

CREATE PROCEDURE sp_course_summary (
    IN p_course INT,
    IN p_term INT
)
BEGIN
    SELECT
        course_code,
        course,
        term_name,
        SUM(response_count) AS response_count,
        ROUND(AVG(overall_average), 2) AS overall_average

    FROM v_assignment_summary

    WHERE course_id = p_course
      AND term_id = p_term

    GROUP BY
        course_code,
        course,
        term_name;
END$$


-- 13. Feedback count function

CREATE FUNCTION fn_feedback_count (
    p_assignment INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE n INT;

    SELECT COUNT(*)
    INTO n
    FROM feedback
    WHERE assignment_id = p_assignment;

    RETURN n;
END$$


-- 14. Criterion average function

CREATE FUNCTION fn_criterion_average (
    p_assignment INT,
    p_criterion VARCHAR(20)
)
RETURNS DECIMAL(5, 2)
READS SQL DATA
BEGIN
    DECLARE v DECIMAL(5, 2);

    SELECT ROUND(AVG(r.rating), 2)
    INTO v

    FROM feedback_rating AS r

    JOIN feedback AS f
        ON f.feedback_id = r.feedback_id

    WHERE f.assignment_id = p_assignment
      AND r.criterion = p_criterion;

    RETURN v;
END$$

DELIMITER ;
