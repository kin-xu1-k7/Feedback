# Functional dependencies and normalization

For this schema, keys determine descriptive attributes:

- `role_id → role_name`; `user_id → role_id,email,display_name,password_hash,active,created_at`; `email → user_id,...`.
- `student_id → user_id,student_code,program`; `student_code → student_id,...`; `faculty_id → user_id,faculty_code,department`.
- `course_id → course_code,title,department`; `term_id → term_name,starts_on,ends_on,feedback_opens,feedback_closes`.
- `assignment_id → faculty_id,course_id,term_id`; `(faculty_id,course_id,term_id) → assignment_id`.
- `feedback_id → student_id,assignment_id,comment,submitted_at,updated_at`; `(student_id,assignment_id) → feedback_id`.
- `(feedback_id,criterion) → rating`.

**1NF:** Attributes contain single scalar values. Each criterion score has its own row rather than a repeating rating array.

**2NF:** Every non-key attribute depends on its complete candidate key. `FEEDBACK_RATING.rating` depends on the full composite key `(feedback_id,criterion)`. Other relations use single-column surrogate keys, with alternate unique keys where relevant.

**3NF:** Non-key attributes depend on their relation's key and not transitively on another non-key attribute. Role labels, student/faculty profiles, course and term descriptions are stored once in their own tables. Feedback stores only references plus its own comment/timestamps. Faculty/course/term descriptive values are reached through `FACULTY_COURSE`; they are not copied into feedback.

The two summary views are derived relations and do not store duplicate facts. The audit table intentionally stores change events; its feedback identifier is a historical reference and not configured to cascade.
