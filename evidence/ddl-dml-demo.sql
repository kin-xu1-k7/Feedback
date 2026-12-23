SELECT 'DDL: session-scoped temp table with PK and CHECK' AS demo;
CREATE TEMPORARY TABLE lab_demo (
  id INT PRIMARY KEY,
  note VARCHAR(40) NOT NULL,
  score TINYINT NOT NULL CHECK (score BETWEEN 1 AND 5)
);
SHOW CREATE TABLE lab_demo;
INSERT INTO lab_demo VALUES (1, 'before update', 4);
SELECT * FROM lab_demo;
UPDATE lab_demo SET note='after update' WHERE id=1;
SELECT ROW_COUNT() AS update_affected_rows;
SELECT * FROM lab_demo;
DELETE FROM lab_demo WHERE id=1;
SELECT ROW_COUNT() AS delete_affected_rows;
SELECT COUNT(*) AS remaining_temp_rows FROM lab_demo;
