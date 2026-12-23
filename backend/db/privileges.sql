-- Run as an administrative MySQL account. The application connects with a local root account only for this isolated demo.
CREATE USER
IF NOT EXISTS'feedback_reader'@'localhost'
IDENTIFIED BY'DemoReader!26';
GRANT
SELECT
ON feedback_demo.v_assignment_summary TO 'feedback_reader'@'localhost';
SHOW GRANTS FOR 'feedback_reader'@'localhost';
REVOKE
SELECT
ON feedback_demo.v_assignment_summary
FROM 'feedback_reader'@'localhost';
SHOW GRANTS
FOR 'feedback_reader'@'localhost';
DROP USER
IF EXISTS 'feedback_reader'@'localhost';
