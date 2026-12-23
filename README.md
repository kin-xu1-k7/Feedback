# Student Feedback & Faculty Performance Analysis System

A full-stack academic project for collecting student feedback and presenting faculty performance insights using **Node.js, MySQL, HTML, CSS and JavaScript**.

The application includes role-based portals for students, faculty, coordinators and administrators. It uses a MySQL relational database and SQL-based reporting operations with synthetic demonstration data.

---

## Website Preview

### Landing Page
![Landing Page](report_assets/screenshots/testing/landing-full-live.png)

### Admin Dashboard
![Admin Dashboard](report_assets/screenshots/admin/admin-dashboard-live.png)

### Coordinator Dashboard
![Coordinator Dashboard](report_assets/screenshots/coordinator/coordinator-dashboard-live.png)

### Faculty Dashboard
![Faculty Dashboard](report_assets/screenshots/faculty/faculty-dashboard-live.png)

### Student Dashboard
![Student Dashboard](report_assets/screenshots/student/student-dashboard-live.png)

---

## Features

- Role-based portals for students, faculty, coordinators and administrators.
- Student feedback submission and editing for eligible course offerings.
- Faculty feedback analytics and performance summaries.
- Coordinator tools for feedback-cycle and course-offering management.
- Administrative management features.
- Visualisations of feedback and performance trends.
- Relational database schema with constraints and relationships.
- SQL queries, views, indexes, stored programs, triggers and transaction examples.

## Technology Stack

| Technology | Purpose |
|---|---|
| HTML, CSS, JavaScript | Frontend interface |
| Node.js | Backend runtime and HTTP API |
| MySQL 8.0 | Relational database |
| SQL | Data definition, manipulation and analysis |
| PowerShell | Local database setup and administration |

The backend uses Node.js built-in HTTP functionality; Express is not required.

## Database Implementation

The project demonstrates:

- Entity Relationship modelling and relational schema design.
- Normalisation up to Third Normal Form (3NF).
- DDL and DML operations.
- Joins, aggregate queries and subqueries.
- Views and indexes.
- Stored procedures and functions.
- Cursor-based programming and triggers.
- Transaction management using COMMIT, ROLLBACK and SAVEPOINT.
- GRANT and REVOKE privilege examples.
- A representative JSON document for NoSQL concept illustration.

The canonical MySQL implementation is in `backend/db/`. The separate Oracle SQL/PLSQL source set is in `backend/db/oracle/`; it is not used by the website backend.

## Project Structure

```text
Student-Feedback-and-Faculty-Performance-Analysis/
├── backend/
│   ├── app.js
│   └── db/
│       ├── oracle/
│       ├── schema.sql
│       ├── seed.sql
│       ├── queries.sql
│       ├── programs.sql
│       ├── transactions.sql
│       └── privileges.sql
├── frontend/
│   └── public/
│       └── index.html
├── docs/
├── evidence/
│   ├── sql_run_demo/
│   └── sql_screenshots/
├── report_assets/
│   ├── diagrams/
│   └── screenshots/
├── scripts/
│   ├── setup-db.ps1
│   └── report-generation scripts
├── .env.example
├── .gitignore
├── LICENSE
├── Lab_Report.md
├── PRD.md
├── README.md
├── TEST_RESULTS.md
├── package.json
└── package-lock.json
```

## Installation and Setup

### Prerequisites

- Node.js 22.13 or later.
- MySQL Server 8.0.
- Git.
- Windows PowerShell.

### 1. Clone the repository

```powershell
git clone https://github.com/kin-xu1-k7/Student-Feedback-and-Faculty-Performance-Analysis.git

cd Student-Feedback-and-Faculty-Performance-Analysis
```

### 2. Install project dependencies

```powershell
npm install
```

The current backend uses Node.js built-in modules and does not require Express.

### 3. Configure environment variables

Create a local `.env` file from the example:

```powershell
if (-not (Test-Path .env)) {
    Copy-Item .env.example .env
}
```

Update `.env` with your local database settings and a unique session secret:

```env
PORT=3000
SESSION_SECRET=replace-with-a-long-random-local-secret
MYSQL_HOST=127.0.0.1
MYSQL_PORT=3306
MYSQL_USER=root
MYSQL_PASSWORD=your-local-mysql-password
MYSQL_DATABASE=feedback_demo
```

Replace the password and session secret with your own local values.

**Important:** Do not commit `.env`. It is excluded through `.gitignore`. The `.env.example` file contains placeholders only.

### 4. Set up the database

Ensure your MySQL Server 8.0 service is running.

Create the demonstration database:

```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3306 -u root -p -e "CREATE DATABASE IF NOT EXISTS feedback_demo;"
```

Import the database schema:

```powershell
Get-Content .\backend\db\schema.sql -Raw | & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3306 -u root -p
```

Import the demonstration data:

```powershell
Get-Content .\backend\db\seed.sql -Raw | & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3306 -u root -p feedback_demo
```

Enter your MySQL root password whenever prompted.

**Important:** The schema and seed scripts are intended for local demonstration setup. The schema recreates project tables, and the seed script resets and repopulates demonstration data. Do not execute them against a database containing data you need to preserve.

### 5. Start the application

```powershell
npm start
```

Open the application in your browser:

```text
http://localhost:3000
```

Keep the terminal running while using the application.

## Documentation and Evidence

- `PRD.md` — Product requirements and system specifications.
- `Lab_Report.md` — Academic RDBMS project report.
- `TEST_RESULTS.md` — Documented testing results and limitations.
- `docs/` — Database design and technical documentation.
- `evidence/` — SQL demonstrations and execution evidence.
- `report_assets/` — Diagrams, screenshots and report-generation resources.
- `scripts/` — Database setup and report-generation scripts.

## Security and Project Scope

- Environment-specific settings belong in the local `.env` file.
- `.env` and the local MySQL data directory are excluded through `.gitignore`.
- `.env.example` contains placeholders, not local credentials.
- The project uses synthetic academic demonstration data.
- This is an academic local demonstration, not a production university deployment.

## License

This project is licensed under the terms specified in the [LICENSE](LICENSE) file.

---

**Project:** Student Feedback & Faculty Performance Analysis System  
**Database:** MySQL 8.0  
**Backend:** Node.js