# Student Management System

A school portal for course registration, attendance, grading and academic reports. Administrators can trace grade changes, teachers can work with a whole class at once, and students can follow their results across semesters.

**[Open the live demo](https://student-management-kohl-zeta.vercel.app/login)** · [Local setup](#run-locally) · [Academic rules](docs/WORKFLOWS.md) · [Dữ liệu bàn giao](database/README.md) · [Vận hành Alwaysdata](ALWAYSDATA.md)

## Live demo

Choose a role under **Explore the demo**, then select **Sign in**. The buttons fill in the credentials. All three accounts use the password `password`. Open **Workspace** from the account menu and sign out before switching roles.

| Role | Email | What to try |
|---|---|---|
| Admin | `admin1@school.test` | Open **Academic reports** and **Activity log**. Inspect an **Exam ban review** to compare the previous and corrected scores. |
| Teacher | `gv001@school.test` | Open **My course sections → DEMO-19-1**. Compare **Grades**, **Attendance** and **History** for the section. |
| Student | `sv0001@school.test` | Open **Course registration**, then view **My course sections**, **Grades** and **Attendance**. |

The demo uses shared, fictional records. **Changes are saved.** Please leave the account credentials and academic records intact. Use a private local installation for editing exercises.

![Administrator workspace with enrollment figures and grade distribution](docs/screenshots/admin.png)

| Teacher · Class grade sheet | Student · Attendance history |
|---|---|
| [![Teacher grade sheet with six practice students](docs/screenshots/teacher.png)](docs/screenshots/teacher.png) | [![Student attendance totals and session records](docs/screenshots/student.png)](docs/screenshots/student.png) |

These screenshots use the project's React components rendered offline with data from the handover snapshot. Click either smaller image for the full view.

## How the portal works

```text
Browser
  ├── React 19 + Vite on Vercel
  └── API requests, direct HTTPS or Vercel /api proxy
        └── Laravel 13 + Sanctum on Alwaysdata
              ├── MySQL for records, history and tokens
              └── Persistent post images and PDF generation with dompdf
```

- [Frontend](frontend/src) uses role-based routes, Axios, unsaved edit warnings and retry controls. [Vercel rewrites](frontend/vercel.json) handle API and image paths on the demo host before the React fallback.
- [Backend](backend/app) checks roles and record ownership. Services apply enrollment and grading rules, and repositories handle queries. Grade and attendance writes include a version to catch concurrent edits.
- [Database](database/README.md) includes a standalone teaching dataset. On 18 December 2026 it contained **97 accounts, 174 enrollments, 174 grade records and 1,308 attendance marks across 215 class sessions**. All 28 exam-ban reviews were resolved.
- [Workflow notes](docs/WORKFLOWS.md) cover weighted scores, GPA, registration limits, PDF exports, audit history, the news portal and account recovery.

## Run locally

Use a fresh checkout containing the handover files. You need PHP 8.3+ with PDO MySQL, Composer 2, MySQL 8.0.16+ and Node.js 20.19+ on the 20.x line or Node.js 22.12+ with npm. PHP SQLite is also needed for the backend tests.

### 1. Create an isolated database

Follow the [local database instructions](database/README.md) to import `database/demo.sql` into a **new, empty** database named `student_portal_demo_local`. This file includes the schema. Keep the older `schema.sql` and `seed.sql` separate.

The sample semester runs from **5 September 2026 to 15 January 2027**. Registration checks the current date in the school time zone. Outside this window you can still view the saved records.

### 2. Start Laravel

From the project root, enter `backend` and run `composer install`. For a new installation, copy `.env.example` to `.env` if it does not exist. Keep existing application keys private. Set the following values and fill in your own local MySQL password.

```dotenv
APP_ENV=local
APP_URL=http://127.0.0.1:8000
FRONTEND_URL=http://127.0.0.1:5173
SCHOOL_TIMEZONE=Asia/Ho_Chi_Minh
DEMO_MODE=true
DEMO_ALLOW_RESET=false
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=student_portal_demo_local
DB_USERNAME=portal_local
DB_PASSWORD=
```

Run `php artisan key:generate` **only for a fresh installation with an empty APP_KEY**. Then run the following from `backend/`.

```bash
php artisan portal:check
php artisan serve --host=127.0.0.1 --port=8000
```

### 3. Start React

In another terminal, start from the project root.

```bash
cd frontend
npm ci
npm run dev -- --host 127.0.0.1 --port 5173 --strictPort
```

Open [the local login page](http://127.0.0.1:5173/login). Development defaults to `http://127.0.0.1:8000/api`. If `frontend/.env.local` sets `VITE_API_URL`, match the Laravel port and restart Vite. See [the example environment](frontend/.env.example).

## Verification

| Recorded milestone | Result |
|---|---|
| 19.50 · Deployed demo checks | `ALL CHECKS PASSED` |
| 19.51 · Browser checks | `3/3 UI CHECKS PASSED` across Admin, Teacher and Student |

These results belong to the deployed demo. The [handover checklist](docs/RELEASE.md) records which files were checked offline and what remains to verify in a fresh installation.

For development, use isolated test data. Run the backend checks from `backend/` and the frontend checks from `frontend/`.

```bash
# backend/
php vendor/bin/phpunit --testdox
php tests/portal-smoke.php

# frontend/
node --test src/loginRedirect.test.js src/portalConfig.test.js src/session.test.js src/utils.test.js
npm run lint
npm run build
```

For the existing demo, follow the [Alwaysdata and Vercel guide](ALWAYSDATA.md). The public demo uses Laravel staging mode. Production installations block school demo accounts.
