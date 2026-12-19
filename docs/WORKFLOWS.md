# Portal workflows

[Project overview](../README.md) · [School settings](../backend/config/school.php) · [API routes](../backend/routes/api.php)

## From registration to grade review

1. An administrator defines departments, subjects, semesters, classes and course sections. A section needs a teacher, a timetable, a room and a capacity. Student and teacher records are linked to user accounts.
2. A student sees eligible sections under **Course registration**. The server rechecks capacity, duplicate subjects, prior passes, the timetable and the credit limit when saving. Cancellation requires a current enrollment without grades or attendance. Unmatched attendance must be reviewed before re-enrollment.
3. The registration records the class and credits at enrollment. Reports fall back to current values for old records without that history.
4. Teachers work with their own course sections. They can view assigned homeroom classes, record attendance and submit a class grade sheet. Administrators can review exceptions.
5. Students see their weekly schedule, transcript, GPA, attendance by section and individual session history. Reports and grade sheets can be exported as PDFs.

## Academic rules

| Area | Default behavior |
|---|---|
| Capacity | Up to 60 students per class, 2 homerooms per teacher, 6 teaching sections per teacher per semester and 24 credits per student per semester. |
| Schedule | Semester dates cannot overlap. The current semester must include today's school date for registration. Section changes must preserve capacity and avoid conflicts for rooms, teachers and enrolled students. |
| Grades | A midterm precedes the final. The total uses 40% midterm and 60% final. A score of 4.0 or above passes. Teacher edits lock more than 14 days after the semester ends. |
| Attendance | Only scheduled dates within the semester, up to today, are eligible. Sessions before enrollment are excluded. Missing marks are shown separately. |
| Exam eligibility | After at least 5 eligible sessions, absences above 20% block the final. Exactly 20% remains eligible. |
| Academic standing | Confirmed grades contribute to weighted averages and GPA. Passed courses earn credits. An average below 4.0 triggers a warning. Scholarship eligibility requires at least 8.0, 15 credits and no failed subject. |
| Reports | Filter by academic year, semester or class. Compare pass rates, course and class averages, high performers, warnings and scholarship eligibility. |

The school clock defaults to `Asia/Ho_Chi_Minh`. The dashboard attendance percentage counts marked sessions. The exam eligibility calculation uses distinct eligible section dates. The two denominators can differ when attendance is incomplete.

## Editing safely

- **Grades**. The client submits each enrollment once with its last read `version`, `midterm` and `final`. A blank score is an explicit `null`. Malformed batches are rejected. Valid batches can save some rows and report conflicts on others. Review **Use saved** and **Keep my edits** before retrying.
- **Attendance**. **Mark unmarked students present** fills remaining rows. Each save includes the eligible roster and mark versions. A conflict rolls back the date's batch. Draft grade changes survive an attendance save.
- **History**. Open **Activity log** as an administrator or **History** inside a teacher's section. Review affected absence dates before resolving a disputed final. Correct the attendance record if it is wrong, or clear the final if the ban is confirmed. History preserves the previous values. A new attendance change that would invalidate a recorded final is rejected.
- **PDFs**. Students can filter transcripts by academic year, semester and subject. Teachers can export a section grade sheet. Administrators can export academic reports, class grade sheets and student results.
- **Recovery**. A failed read offers a retry. A network error during session verification preserves the token. A 401 ends the session. Edited forms prompt before discarding changes.

## News and accounts

| Path | Purpose |
|---|---|
| `/login`, `/workspace` | Sign in and open the role-specific workspace. Shared articles return to the requested page after login. |
| `/`, `/news`, `/category/:slug`, `/search?q=` | Authenticated news, categories and search. |
| `/posts/:id` | Article, related stories, comments, sharing and account-based likes. Repeating a like request preserves its state. |
| `/announcements` | Notifications for the user's role. |
| `/about`, `/contact` | School information, messages and guest account support. |
| `/forgot-password`, `/reset-password` | Password recovery. Single-use links expire after 60 minutes. A reset ends existing sessions. |
| `/admin/activity`, `/admin/reports` | Administrative history, exam reviews and academic reports. |
| `/teacher/courses/:id` | Teacher roster, grades, attendance and activity history. |
| `/student/registration`, `/student/grades`, `/student/attendance` | Enrollment options, results and attendance history. |

Administrators manage posts, categories, comments and contact requests. Post images live in `backend/public/uploads/posts`. Users can remove their own comments. Moderation filters duplicates, links and blocked terms. The default login limit is five attempts with a 15-minute lockout.

## Code map

| Laravel directory | Responsibility |
|---|---|
| [Controllers](../backend/app/Http/Controllers/Api) and [requests](../backend/app/Http/Requests) | HTTP endpoints, validation and responses |
| [Services](../backend/app/Services) | Academic rules, transactions and access decisions |
| [Repositories](../backend/app/Repositories) and [models](../backend/app/Models) | Eloquent queries, filters, pagination and relationships |
| [Support](../backend/app/Support) | Grading, the school calendar, image storage and backups |
| [Domain service provider](../backend/app/Providers/DomainServiceProvider.php) | Bindings between contracts and implementations |

React pages are grouped by role in [frontend/src/pages](../frontend/src/pages). Shared components include the workspace, activity log, account menu and dialogs. [API configuration](../frontend/src/portalConfig.js) determines how the browser reaches Laravel.
