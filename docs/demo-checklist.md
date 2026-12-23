# Demonstration and capture checklist

1. Start the local MySQL server and the website using README commands; check `/health` reports `database: connected`.
2. Sign in as `student@demo.local`; show an eligible task and submit all four ratings for CSE205. Verify confirmation and task status. Try a rating outside 1–5 using direct API input and show rejection.
3. Sign out, sign in as `faculty@demo.local`; show the six-response assignment aggregate (threshold met). Sign in as `faculty2@demo.local`; show the three-response suppression message.
4. Use the role's **Guided tour** button to walk through actual dashboard sections. As coordinator/admin, create a course if needed, assign its offering to active faculty and a term, then verify it appears in student tasks.
5. On analytics, inspect the cumulative rating line and response-volume bars, open the accessible data table, switch criterion/term selectors, and compare courses for a common term. Explain that values stay hidden until five responses are present.
6. Run the numbered retrieval queries, view and object scripts, transaction script, and privilege script using MySQL CLI.
7. Open ER diagram and report. Explain 3NF, uniqueness, date window and retention constraints.

## Screenshots to capture manually
- Landing/login screen before sign-in.
- Student task list and submitted confirmation.
- Faculty threshold-met summary and below-threshold suppression.
- Role-specific guided tour, analytics line and response-volume bars, accessible data table, criterion trend, and same-term course comparison.
- Coordinator/admin analytics and course offering form, including one filtered view and the downloaded aggregate CSV.
- MySQL output for query set, both views, index metadata, procedures/functions/cursor, trigger audit counts, transaction checks, and grants/revoke.

No browser screenshot is included yet; do not treat the checklist as captured evidence.
