SET SERVEROUTPUT
ON
PROMPT -- View output
SELECT *
FROM v_assignment_summary
ORDER BY assignment_id;
SELECT *
FROM v_faculty_summary
ORDER BY faculty_id;
PROMPT -- Stored procedures and functions
BEGIN sp_assignment_summary
(
  1
)
;
sp_course_summary
(
  1,
  1
)
;
DBMS_OUTPUT.PUT_LINE
(
  'count='
  || fn_feedback_count
  (
    1
  )
  ||
  '; clarity='
  || fn_criterion_average
  (
    1,
    'clarity'
  )
)
;
END;
/
PROMPT -- Explicit cursor program
DECLARE
CURSOR c IS
SELECT faculty, response_count, overall_average
FROM v_faculty_summary
ORDER BY faculty_id;
v c % ROWTYPE;
BEGIN
OPEN c;
LOOP
FETCH c INTO v;
EXIT
WHEN c % NOTFOUND;
DBMS_OUTPUT.PUT_LINE
(
  v.faculty ||
  ' | responses='
  || v.response_count ||
  ' | average='
  || v.overall_average
)
;
END
LOOP;
CLOSE c;
END;
/
PROMPT -- Trigger update proof
SELECT COUNT
(
  *
)
AS before_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment_text =
'Oracle trigger verification'
WHERE feedback_id = 1;
SELECT COUNT
(
  *
)
AS after_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment_text =
'Clear examples'
WHERE feedback_id = 1;
COMMIT;
PROMPT -- Index existence
SELECT index_name, table_name, column_name
FROM user_ind_columns
WHERE index_name IN
(
  'IX_ASSIGNMENT_TERM_COURSE'
  ,
  'IX_FEEDBACK_ASSIGNMENT'
)
ORDER BY index_name, column_position;
