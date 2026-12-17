# Student Management System

**Existing Alwaysdata demo** — Follow the [staging upgrade guide in Vietnamese](ALWAYSDATA.md). Back up MySQL first. Use only `php artisan portal:upgrade` for database changes. Keep the current Vercel frontend until the server checks pass.

```
student-management/
├── backend/    Laravel 13 (REST API + Sanctum tokens)
├── frontend/   React 19 + Vite (talks to the API with axios)
└── database/
    ├── schema.sql   creates the database and application tables
    └── seed.sql     sample data for local development
```

## Running the project

### 1. Database (MySQL 8+)

Run the SQL commands below **only for a fresh demo installation**. The schema drops existing tables and the seed clears existing records. Skip both commands when using an existing database.

```bash
mysql -uroot -p --default-character-set=utf8mb4 -e "source database/schema.sql"
mysql -uroot -p --default-character-set=utf8mb4 -e "source database/seed.sql"
```
Connection settings live in `backend/.env` (`DB_DATABASE=student_management`, `DB_USERNAME=root`, `DB_PASSWORD=` your MySQL password). Copy `backend/.env.example` to `backend/.env` and adjust these values.

### 2. Backend
```bash
cd backend
composer install
php artisan key:generate
php artisan serve --port=8000   # http://127.0.0.1:8000
```
> For a fresh local setup, run `php artisan portal:upgrade` after importing the demo data to add any missing tables and columns. The application uses SQL and portal updates instead of general Laravel migrations.

### 3. Frontend
```bash
cd frontend
npm install
npm run dev              # http://127.0.0.1:5173
```
The Vite development server defaults to `http://127.0.0.1:8000/api`. If `frontend/.env.local` sets `VITE_API_URL=http://127.0.0.1:8001/api`, run the backend with `php artisan serve --port=8001`. Restart Vite after changing the API address.

## Demo accounts (password: `password`)
| Role | Email |
|---|---|
| Admin | `admin1@school.test` … `admin5@school.test` |
| Teacher | `gv001@school.test` … `gv025@school.test` |
| Student | `sv0001@school.test` … `sv0060@school.test` |

Try grading and attendance with `gv025@school.test` in section `LHP003`. Teacher edits are locked 14 days after a semester ends. When creating a new student or teacher, the admin must set a password with at least eight characters, including a letter and a digit. On an edit, leave the password empty to keep the existing one.

## Seed data
users 90 · departments 20 · teachers 25 · classes 20 · students 60 · subjects 30 · semesters 20 · courses 30 · enrollments 150 · grades 150 · attendances 200 · announcements 20 · posts 24 · categories 20 · comments 40 · contact_messages 20

## Backend architecture

```
Request → Route → Controller → FormRequest → Service → Repository → Model
```

| Folder in `backend/app` | Role |
|---|---|
| `Http/Controllers/Api` | Thin: receive the request, call a service, return JSON. `ResourceController` is shared by the CRUD controllers |
| `Http/Requests` | FormRequests: validate incoming data |
| `Contracts/Services`, `Services` | Interfaces and business logic (transactions, rules, data-level authorization) |
| `Contracts/Repositories`, `Repositories` | Interfaces and Eloquent queries. `BaseRepository` handles search, filters and pagination |
| `Contracts/Support`, `Support` | Utilities: image storage (`ImageStorageInterface`), transactions (`TransactionInterface`), grading (`GradeCalculator`) |
| `Providers/DomainServiceProvider` | Binds interfaces to implementations in one place |
| `Models` | Eloquent models and relations |

Layering rules: controllers contain no business logic; services never call `DB`, run queries or touch lazy relations, all data access goes through repository interfaces; only repositories work with Eloquent.

To add a new entity: create the Model, `XRepositoryInterface` + `XRepository`, a service if it has its own rules, `XRequest` and `XController`, then register them in `DomainServiceProvider`.

## PDF export, filters and class-wide grading

- **PDF export** (dompdf with the DejaVu font):
  - Students: on the Grades page, filter by academic year, semester and subject, then press **Export PDF**.
  - Teachers and admins: **Export grade sheet (PDF)** on the course section page.
  - Admins: the **PDF** button in the student list (choose a semester) and **Export PDF** on the Academic reports page.
- **Filters**: students (cohort, department, class, gender, status), classes (department, cohort), course sections (academic year, semester, department, teacher), semesters (academic year), teachers (department, degree), reports (academic year, semester, class).
- **Class-wide grading** — Edit scores and press **Save class grades** once. Each API row must contain a unique `enrollment_id`, the last read `version`, and both `midterm` and `final`. Send an explicit `null` for a blank score. The API rejects malformed batches before saving. For valid batches it reports grading rule violations and stale versions by row and saves the other rows. Review saved values before choosing **Use saved** or **Keep my edits**. Each change is recorded in the section’s **History** tab.
- **Attendance** — Mark each student or use **Mark unmarked students present** to fill only the remaining rows. Saving requires the entire current roster and the last read version for each mark. A conflicting change rolls back the full date. The section session count uses distinct dates with at least one attendance record. A missing student record appears as unmarked and never adds an absence. The dashboard attendance percentage uses only that student's marked sessions.
- **Academic standing** — Earned credits count passed courses. Only confirmed grades contribute to GPA and earned credits. Warnings and scholarship eligibility use the latest graded semester in the selected period and are hidden when filtering by subject.
- **Comments** require a login; users can delete their own comments and admins can delete any.
- **Dialogs** use SweetAlert2 (delete confirmations, notifications, semester picker for PDF export). Destructive operations and bulk grading ask for confirmation; ordinary saves and comments use direct submission with feedback.

## Business rules (configurable in `backend/config/school.php`)

| Area | Rules | Handled in |
|---|---|---|
| Course registration | Students may register only for the current semester with complete, compatible timetables. Each transaction rechecks capacity, the 24-credit limit, duplicate subjects and prior passes (score ≥ 4.0). Cancellation requires a current registration without grades or attendance. Prior unmatched attendance blocks re-enrollment until reviewed. | `EnrollmentService`, `RegistrationService` |
| Opening sections | Check teacher and room availability and a maximum of 6 sections per teacher per semester. After enrollment, keep the subject and semester, avoid timetable conflicts for enrolled students and keep enough seats. Sections with grades or attendance cannot be deleted. | `CourseService` |
| Grading | A midterm is required before a final; more than 20% absences (from 5 sessions) means an exam ban; teachers are locked out 14 days after the semester ends (admins can still edit) | `TeacherPortalService` |
| Attendance | No attendance for future dates or dates outside the semester | `TeacherPortalService` |
| Academic standing | 10-point and 4.0 GPA, classification, credits passed/failed, academic warning (semester average < 4.0), scholarship eligibility (average ≥ 8.0, no failed subject, ≥ 15 credits) | `AcademicService`, `GradeCalculator` |
| Reports | Per-semester statistics: pass rate, averages by course section and class, top students, warning and scholarship lists | `ReportService` |
| Classes, teachers, students | Max 60 students per class; homeroom teacher must be in the same department, max 2 classes; classes with students cannot be deleted; students with grades or attendance cannot be deleted; teachers teaching in the current semester cannot be locked | `SchoolClassService`, `StudentService`, `TeacherService` |
| Semesters | Dates cannot overlap; the current semester or one with sections cannot be deleted | `SemesterService` |
| Security | Login locks for 15 minutes after 5 failed attempts. Changing your own password ends all other sessions. An administrator resetting a password or locking the account ends all its sessions. | `AuthService`, `StudentService`, `TeacherService` |
| Comments | Blocks banned words, too many links and duplicates within 60 seconds; strips HTML | `CommentService` |

## Authenticated news portal
| Route | Content |
|---|---|
| `/` | Home: slider, statistics, latest news, most read, announcements, categories |
| `/news` | All posts (sort by Latest / Hot / Most read, pagination) |
| `/category/:slug` | Posts in a category |
| `/search?q=` | Search results |
| `/posts/:id` | Post detail: views, likes, sharing, comments, related posts |
| `/about`, `/contact` | About page and contact form. Guests see the account support form at `/contact`. |
| `/forgot-password`, `/reset-password` | A single-use link expires after 60 minutes. Resetting ends all sessions. Locked users must contact school support. |
| `/login`, `/workspace` | Sign in and the role-based workspace (`/admin` redirects here) |

Admins also manage categories, comments and contact messages (`/admin/categories`, `/admin/comments`, `/admin/messages`) and posts at `/admin/posts` (image upload, description, content). Post images are stored in `backend/public/uploads/posts`. Likes require an account and are stored per user; repeated like/unlike requests are idempotent. Existing aggregate like counts are preserved as historical counts.

## Features by role

**Everyone**: sign in/out (token), role-based dashboard, announcements by audience, profile editing, password change.

**Admin**: CRUD for students, teachers (created together with an account), departments, classes (homeroom teacher), subjects, semesters (set the current semester), course sections (teacher, schedule, room, capacity); add or remove students from a section (duplicate and capacity checks); announcements; lock/unlock accounts; search, filters, pagination, statistics and academic reports.

**Teacher**: view assigned sections, enter midterm and final scores for the whole class (total is computed at 40/60 with an A–F grade), take attendance by date, access only their own sections.

**Student**: course registration, schedule and sections, grades with GPA by credits, attendance history and attendance rate, PDF transcript.

## Portal workflow update

- Admins can open **Activity log** at `/admin/activity` to inspect changes and find final scores that conflict with exam bans. The original scores remain available for review. Open a section, expand **Absence dates**, and check the source records. Correct an inaccurate mark or clear the final score if the school confirms the ban. A new attendance change that would conflict with an existing final is rejected until the conflict is addressed.
- All news pages require sign-in. A shared article returns to that article after login; ordinary login opens News.
- `/workspace` is the overview for every role. The same account menu is available in News and the workspace. `/admin` remains a compatibility redirect.
- School news is a post category; Your notifications is the role-filtered announcement feed.
- Failed reads display an error and retry control. A failed session check caused by network/server errors preserves the token; only a 401 expires the session.
- Grade drafts are not cleared when saving attendance. Leaving an edited form or changing an attendance date asks before discarding. Reload/close uses the browser's unsaved-changes warning.

### One-time additive database update

Back up the existing database and files before upgrading. From `backend`, run the following commands against the configured MySQL database.

```powershell
php artisan portal:backup
php artisan portal:upgrade
php artisan portal:check
```

The upgrade adds missing tables for likes, activity and password recovery, version columns for grades and attendance, and nullable columns for class and credit history. It can run repeatedly. Existing registrations keep their original data. New registrations capture the class and credits at enrollment. Reports use current class and credit values for older registrations without recorded history. Never reload the schema or seed on an existing installation.

Set `SCHOOL_TIMEZONE` to the school's local time zone (default `Asia/Ho_Chi_Minh`). Registration and attendance use the school date. Attendance entry is restricted to scheduled days within the semester. The exam ban calculation excludes classes before the student enrolled. Run `portal:check` to detect timetable conflicts and inconsistent records before releasing results. The command also reports unmarked attendance separately. Missing marks do not count as absences.

### Production and disaster recovery

1. Use `backend/.env.production.example` as a template. Set real HTTPS origins, MySQL credentials, mail delivery, a private writable backup path and persistent keys. Preserve the existing `APP_KEY` during upgrades. Run `php artisan key:generate` only for a new installation.
2. For a fresh, empty `student_management` database, initialize with `database/schema.sql` alone. Run `php artisan portal:first-admin` with a school email and a password of at least 12 characters including letters and digits. Production blocks `@school.test` accounts and demo commands.
3. Run `npm ci` and `npm run build` in `frontend`. Serve `dist` with an SPA fallback and route `/api` and `/uploads` to the Laravel public directory. For a separate API host, set `VITE_API_URL` to the HTTPS API URL including `/api` at build time. Keep the existing Vercel value for the demo.
4. Run `php artisan config:cache` and `php artisan portal:check --production` from `backend`. Verify reset email delivery using a school test inbox. Local `MAIL_MAILER=log` writes notifications to the Laravel log.
5. Enable PHP Zip with AES support and configure the MySQL client and dump executable paths. Set `BACKUP_DAILY=true` and run `php artisan schedule:run` every minute. Backups run at 02:00 UTC. Keep each encrypted ZIP with its `.hmac` file off the server. Store the original `BACKUP_KEY` separately. If unset, the archive uses the original `APP_KEY`.
6. To test recovery, place the file pair in `BACKUP_PATH`. Run `php artisan portal:verify <filename.zip>` and `php artisan portal:restore <filename.zip> portal_restore_trial`. Recovery requires permission to create a database. It writes to a new database and stages uploads under `BACKUP_PATH/portal_restore_trial/uploads`. Login and reset tokens are excluded. Validate records and files in isolation and apply any needed upgrades before switching traffic.

### Demo access and recovery

To add interactive recruiter scenarios to an existing database, run from `backend`:

```powershell
php artisan demo:populate --preview
php artisan demo:populate
```

This adds six sample students, three current-semester practice courses for `gv001`, sample grades and attendance, role notifications, an article with comments, and a contact message. `sv0001` is not automatically enrolled in the sample courses; all three are available for registration subject to the normal credit limit. Existing registrations are preserved when this command is rerun. Existing rows and passwords are preserved. Repeating the command skips existing records; it does not reset edits. The preview validates within a transaction and rolls back inserted rows (auto-increment numbers may still advance). An active current semester and the three demo accounts must already exist. If validation fails, all additions are rolled back.

Recruiter walkthrough: Teacher → My course sections → codes starting `DEMO-` for grading/attendance; Student → Registration → Software testing workshop or Portfolio project lab; Admin → Posts, Notifications, Contact messages and academic management. Data added here lives in MySQL; export that database to preserve it when deploying.

`DEMO_MODE=true` (default) labels `admin1@school.test`, `gv001@school.test`, and `sv0001@school.test` as demo accounts. They have the same permissions as normal accounts of their respective roles, including saving, deleting where allowed, liking, commenting and changing their own credentials. Changes are saved to the database. The demo label does not bypass role permissions or validation.

A reset tool is provided but is never run automatically. `php artisan demo:reset` requires `DEMO_ALLOW_RESET=true`, a separately configured database whose name ends in `_demo`, and an interactive confirmation. It restores sample rows from `database/seed.sql` and clears likes and sessions in that demo database. It must never be used for a database holding real data. The reset does not remove uploaded files.

### Verification

```powershell
# From backend with the PHP SQLite extension enabled
php vendor/bin/phpunit --testdox
php tests/portal-smoke.php
# From frontend
node --test src/*.test.js
npm run build
npm run lint
```

Manual acceptance: shared article login; Workspace for all three roles; save attendance while grade edits exist; cancel navigation with unsaved data; session-check network failure and retry; invalid URLs; demo writes within each role and rejection outside that role; two users liking the same article independently.
