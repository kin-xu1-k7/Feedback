# Relational schema
- `APP_ROLE(role_id PK, role_name UQ)`
- `USER_ACCOUNT(user_id PK, role_id FK→APP_ROLE, email UQ, display_name, password_hash, active, created_at)`
- `STUDENT(student_id PK, user_id FK/UQ→USER_ACCOUNT, student_code UQ, program)`
- `FACULTY(faculty_id PK, user_id FK/UQ→USER_ACCOUNT, faculty_code UQ, department)`
- `COURSE(course_id PK, course_code UQ, title, department)`
- `ACADEMIC_TERM(term_id PK, term_name, starts_on, ends_on, feedback_opens, feedback_closes)`
- `FACULTY_COURSE(assignment_id PK, faculty_id FK→FACULTY, course_id FK→COURSE, term_id FK→ACADEMIC_TERM, UQ(faculty_id,course_id,term_id))`
- `FEEDBACK(feedback_id PK, student_id FK→STUDENT, assignment_id FK→FACULTY_COURSE, comment, submitted_at, updated_at, UQ(student_id,assignment_id))`
- `FEEDBACK_RATING(feedback_id PK/FK→FEEDBACK, criterion PK, rating CHECK 1..5)`
- `FEEDBACK_AUDIT(audit_id PK, feedback_id, action_type, changed_at)`

Deletes of referenced data are restricted. Feedback history is retained. `feedback_rating` uses a composite key to allow exactly one rating per criterion per response; the application writes the four required criterion rows.
