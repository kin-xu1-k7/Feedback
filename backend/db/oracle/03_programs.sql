CREATE OR REPLACE PROCEDURE
sp_assignment_summary
(
  p_assignment_id IN NUMBER
)
AS
BEGIN
FOR r IN
(
  SELECT criterion,
  COUNT
  (
    *
  )
  rating_count,
  ROUND
  (
    AVG
    (
      rating
    )
    ,
    2
  )
  average_rating
  FROM feedback_rating
  WHERE feedback_id IN
  (
    SELECT feedback_id
    FROM feedback
    WHERE assignment_id = p_assignment_id
  )
  GROUP BY criterion
  ORDER BY criterion
)
LOOP DBMS_OUTPUT.PUT_LINE
(
  r.criterion ||
  ': '
  || r.rating_count ||
  ' ratings, average='
  || r.average_rating
)
;
END
LOOP;
END;
/
CREATE OR REPLACE PROCEDURE
sp_course_summary
(
  p_course_id IN NUMBER,
  p_term_id IN NUMBER
)
AS v_responses NUMBER;
v_average NUMBER;
BEGIN
SELECT NVL
(
  SUM
  (
    response_count
  )
  ,
  0
)
, ROUND
(
  AVG
  (
    overall_average
  )
  ,
  2
)
INTO v_responses, v_average
FROM v_assignment_summary
WHERE course_id = p_course_id AND
term_id = p_term_id;
DBMS_OUTPUT.PUT_LINE
(
  'responses='
  || v_responses ||
  '; average='
  || NVL
  (
    TO_CHAR
    (
      v_average
    )
    ,
    'N/A'
  )
)
;
END;
/
CREATE OR REPLACE FUNCTION
fn_feedback_count
(
  p_assignment_id IN NUMBER
)
RETURN NUMBER AS v_count
NUMBER;
BEGIN
SELECT COUNT
(
  *
)
INTO v_count
FROM feedback
WHERE assignment_id = p_assignment_id;
RETURN v_count;
END;
/
CREATE OR REPLACE FUNCTION
fn_criterion_average
(
  p_assignment_id IN NUMBER,
  p_criterion IN VARCHAR2
)
RETURN NUMBER AS v_average
NUMBER;
BEGIN
SELECT ROUND
(
  AVG
  (
    r.rating
  )
  ,
  2
)
INTO v_average
FROM feedback_rating r
JOIN feedback f
ON f.feedback_id = r.feedback_id
WHERE f.assignment_id = p_assignment_id AND
r.criterion = p_criterion;
RETURN v_average;
END;
/
CREATE OR REPLACE TRIGGER
trg_feedback_audit_insert AFTER
INSERT
ON feedback
FOR
EACH ROW
BEGIN
INSERT INTO feedback_audit
(
  feedback_id,
  action_type
)
VALUES
(
  :NEW.feedback_id,
  'INSERT'
)
;
END;
/
CREATE OR REPLACE TRIGGER
trg_feedback_audit_update AFTER
UPDATE
ON feedback
FOR
EACH ROW
BEGIN :NEW.updated_at := SYSTIMESTAMP;
INSERT INTO feedback_audit
(
  feedback_id,
  action_type
)
VALUES
(
  :NEW.feedback_id,
  'UPDATE'
)
;
END;
/
CREATE OR REPLACE TRIGGER
trg_feedback_window BEFORE
INSERT
ON feedback
FOR
EACH ROW
DECLARE v_opens DATE;
v_closes DATE;
BEGIN
SELECT t.feedback_opens, t.feedback_closes INTO
v_opens, v_closes
FROM faculty_course a
JOIN academic_term t
ON t.term_id = a.term_id
WHERE a.assignment_id = :NEW.assignment_id;
IF TRUNC
(
  SYSDATE
)
NOT BETWEEN v_opens AND
v_closes
THEN RAISE_APPLICATION_ERROR
(
  - 20001,
  'Feedback window is closed'
)
;
END
IF;
EXCEPTION
WHEN NO_DATA_FOUND
THEN RAISE_APPLICATION_ERROR
(
  - 20002,
  'Unknown faculty-course assignment'
)
;
END;
/
