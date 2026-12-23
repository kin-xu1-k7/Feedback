-- Run as an administrative MySQL account. The application connects with a local root account only for this isolated demo.
CREATE USER
IF NOT EXISTS'evidence_reader_75673a35'@'localhost'
IDENTIFIED BY'<generated-password-redacted>';
GRANT
SELECT
ON feedback_demo_lab.v_assignment_summary TO 'evidence_reader_75673a35'@'localhost';
SHOW GRANTS FOR 'evidence_reader_75673a35'@'localhost';
REVOKE
SELECT
ON feedback_demo_lab.v_assignment_summary
FROM 'evidence_reader_75673a35'@'localhost';
SHOW GRANTS
FOR 'evidence_reader_75673a35'@'localhost';
DROP USER
IF EXISTS 'evidence_reader_75673a35'@'localhost';
