import fs from 'node:fs';
const report = fs.readFileSync('Student_Feedback_RDBMS_Lab_Report.md', 'utf8');
const line = report.split(/\r?\n/).find(value => value.startsWith('{"facultyCode"'));
if (!line) throw new Error('No proposed JSON document found.');
const document = JSON.parse(line);
console.log(`JSON valid: faculty=${document.facultyCode}, course=${document.courseCode}, responses=${document.responseCount}`);
