USE feedback_demo_lab;
DELIMITER $$
DROP PROCEDURE
IF EXISTS sp_cursor_faculty_summaries$$
CREATE PROCEDURE sp_cursor_faculty_summaries()
BEGIN
DECLARE done INT DEFAULT 0;
DECLARE nm VARCHAR(100);
DECLARE n INT;
DECLARE av DECIMAL(5,2);
DECLARE cur CURSOR FOR
SELECT faculty,
SUM(response_count),
ROUND(AVG(overall_average),2)
FROM v_assignment_summary
GROUP BY faculty;
DECLARE CONTINUE HANDLER
FOR NOT FOUND SET done = 1;
OPEN cur;
read_loop :
LOOP
FETCH cur INTO nm, n, av;
IF done = 1
THEN LEAVE read_loop;
END IF;
SELECT nm AS faculty_name,
n AS response_count, av
AS overall_average;
END LOOP;
CLOSE cur;
END$$
DELIMITER ;
-- Index metadata evidence.
SELECT index_name, table_name, column_name
FROM information_schema.statistics
WHERE table_schema =
'feedback_demo_lab'
AND index_name IN('ix_assignment_term_course','ix_feedback_assignment')
ORDER BY index_name, seq_in_index;
-- View evidence.
SELECT *
FROM v_assignment_summary
ORDER BY assignment_id;
SELECT *
FROM v_faculty_summary
ORDER BY faculty_id;
-- Stored procedure/function invocation evidence.
CALL sp_assignment_summary(1);
CALL sp_course_summary(1,1);
SELECT fn_feedback_count(  1)
AS responses, fn_criterion_average(  1,'clarity')
AS clarity_average;
CALL sp_cursor_faculty_summaries();
-- Trigger check: updates add one audit row.
SELECT COUNT(*)
AS before_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment =
'Trigger verification'
WHERE feedback_id = 1;
SELECT COUNT(*)
AS after_count
FROM feedback_audit
WHERE feedback_id = 1;
UPDATE feedback SET comment =
'Clear examples'
WHERE feedback_id = 1;
