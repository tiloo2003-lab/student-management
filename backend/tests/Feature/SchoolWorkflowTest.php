<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SchoolWorkflowTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo(now()->setDate(2026, 11, 15)->midDay());
        config(['database.default' => 'sqlite', 'database.connections.sqlite.database' => ':memory:', 'database.connections.sqlite.url' => null]);
        DB::purge('sqlite');

        DB::unprepared(<<<'SQL'
            CREATE TABLE users (id INTEGER PRIMARY KEY, name, email, password, phone, status, role, created_at, updated_at);
            CREATE TABLE students (id INTEGER PRIMARY KEY, user_id, class_id, student_code, gender, created_at, updated_at);
            CREATE TABLE teachers (id INTEGER PRIMARY KEY, user_id, department_id, teacher_code, created_at, updated_at);
            CREATE TABLE departments (id INTEGER PRIMARY KEY, name);
            CREATE TABLE classes (id INTEGER PRIMARY KEY, code, name, academic_year, department_id, homeroom_teacher_id);
            CREATE TABLE semesters (id INTEGER PRIMARY KEY, name, academic_year, is_current, start_date, end_date);
            CREATE TABLE subjects (id INTEGER PRIMARY KEY, code, name, credits INTEGER);
            CREATE TABLE courses (id INTEGER PRIMARY KEY, code, subject_id INTEGER, teacher_id INTEGER, semester_id INTEGER, day_of_week, start_period, end_period, max_students, created_at, updated_at);
            CREATE TABLE enrollments (id INTEGER PRIMARY KEY, student_id INTEGER, course_id INTEGER, enrolled_at, created_at, updated_at, UNIQUE(student_id, course_id));
            CREATE TABLE grades (id INTEGER PRIMARY KEY, enrollment_id INTEGER UNIQUE REFERENCES enrollments(id) ON DELETE CASCADE, midterm DECIMAL(4,2), final DECIMAL(4,2), total DECIMAL(4,2), letter, created_at, updated_at);
            CREATE TABLE attendances (id INTEGER PRIMARY KEY, student_id INTEGER, course_id INTEGER, date, status, note, created_at, updated_at, UNIQUE(student_id, course_id, date));
            CREATE TABLE announcements (id INTEGER PRIMARY KEY, target_role, created_at);
            CREATE TABLE contact_messages (id INTEGER PRIMARY KEY, name, email, phone, subject, message, is_read, created_at, updated_at);
            CREATE TABLE personal_access_tokens (id INTEGER PRIMARY KEY, tokenable_id INTEGER, tokenable_type, name, token, abilities, last_used_at, expires_at, created_at, updated_at);
            INSERT INTO departments VALUES (1, 'Engineering');
            INSERT INTO classes VALUES (1, 'C1', 'Class 1', '2026', 1, 1);
            INSERT INTO students VALUES (1, 1, 1, 'S1', 'other', NULL, NULL), (2, 2, 1, 'S2', 'other', NULL, NULL);
            INSERT INTO teachers VALUES (1, 3, 1, 'T1', NULL, NULL), (2, 4, 1, 'T2', NULL, NULL);
            INSERT INTO semesters VALUES (1, 'Current', '2026', 1, '2026-09-01', '2027-01-15'), (2, 'Previous', '2025', 0, '2025-09-01', '2026-01-15');
            INSERT INTO subjects VALUES (1, 'A', 'Algorithms', 3), (2, 'B', 'Databases', 4), (3, 'C', 'Web', 2);
            INSERT INTO courses (id, code, subject_id, teacher_id, semester_id, day_of_week, start_period, end_period, max_students)
                VALUES (1, 'L1', 1, 1, 1, 2, 1, 3, 2), (2, 'L2', 2, 1, 1, 3, 1, 3, 2), (3, 'L3', 3, 1, 1, 2, 3, 4, 2);
            SQL);
        DB::unprepared('ALTER TABLE subjects ADD department_id INTEGER DEFAULT 1;
            ALTER TABLE subjects ADD updated_at TEXT;
            ALTER TABLE subjects ADD created_at TEXT;
            ALTER TABLE semesters ADD term INTEGER DEFAULT 1;
            ALTER TABLE semesters ADD updated_at TEXT;
            ALTER TABLE courses ADD room TEXT;');
        require database_path('updates/2026_12_14_portal.php');
        require database_path('updates/2026_12_15_enrollment_history.php');
        foreach ([1 => 'student', 2 => 'student', 3 => 'teacher', 4 => 'teacher', 5 => 'admin'] as $id => $role) {
            User::create(['name' => 'User '.$id, 'email' => "user{$id}@school.test", 'role' => $role, 'status' => 'active', 'password' => 'Initial123']);
        }
    }

    private function signIn(int $id): void
    {
        Sanctum::actingAs(User::findOrFail($id));
    }

    private function roster(): void
    {
        $this->travelTo(now()->setDate(2026, 9, 7)->midDay());
        foreach ([1, 2] as $id) {
            $this->signIn($id);
            $this->postJson('/api/student/registration/1')->assertCreated();
        }
        $this->travelTo(now()->setDate(2026, 11, 15)->midDay());
        $this->signIn(3);
    }

    public function test_dashboard_counts_only_passed_credits_and_subject_filter_does_not_issue_a_semester_warning(): void
    {
        $this->signIn(1);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->postJson('/api/student/registration/2')->assertCreated();
        $this->signIn(3);
        foreach ([1 => 8, 2 => 3] as $id => $score) {
            $this->putJson("/api/teacher/courses/{$id}/grades", ['grades' => [
                ['version' => 0, 'enrollment_id' => $id, 'midterm' => $score, 'final' => $score],
            ]])->assertOk()->assertJsonPath('saved', 1);
        }
        $this->signIn(1);
        $this->getJson('/api/dashboard')->assertOk()->assertJsonPath('counts.credits', 3);
        $this->getJson('/api/student/grades')->assertOk()->assertJsonPath('credits', 7)
            ->assertJsonPath('credits_earned', 3)->assertJsonPath('credits_failed', 4)->assertJsonPath('gpa', 5.14);
        $this->getJson('/api/student/grades?subject_id=2')->assertOk()->assertJsonPath('standing.warning', null);
        $this->deleteJson('/api/student/registration/2')->assertUnprocessable();
        $this->signIn(5);
        $this->getJson('/api/reports/overview')->assertOk()->assertJsonPath('summary.graded', 2)->assertJsonPath('summary.pass_rate', 50);
    }

    public function test_standing_follows_semester_dates_and_the_scholarship_threshold_includes_equality(): void
    {
        DB::table('subjects')->update(['credits' => 5]);
        DB::table('courses')->where('id', 3)->update(['day_of_week' => 4]);
        DB::table('courses')->insert(['id' => 4, 'code' => 'L4', 'subject_id' => 1, 'teacher_id' => 1, 'semester_id' => 2]);
        foreach ([4 => 3, 1 => 8, 2 => 8, 3 => 8] as $id => $score) {
            DB::table('enrollments')->insert(['id' => $id, 'course_id' => $id, 'student_id' => 1]);
            DB::table('grades')->insert(['enrollment_id' => $id, 'midterm' => $score, 'final' => $score, 'total' => $score]);
        }
        $this->signIn(1);
        $grades = $this->getJson('/api/student/grades')->assertOk()
            ->assertJsonPath('semesters.0.semester.id', 1)->assertJsonPath('options.semesters.0.id', 1)
            ->assertJsonPath('semesters.0.credits_earned', 15)->assertJsonPath('standing.warning', null);
        $this->assertStringContainsString('Current', $grades->json('standing.scholarship'));
        $previous = $this->getJson('/api/student/grades?semester_id=2')->assertOk()->assertJsonPath('standing.scholarship', null);
        $this->assertStringContainsString('Previous', $previous->json('standing.warning'));
        $this->getJson('/api/student/grades?subject_id=1')->assertOk()->assertJsonPath('standing.scholarship', null);
        $this->getJson('/api/student/courses')->assertOk()->assertJsonPath('0.course.semester.id', 1);
    }

    public function test_enrollment_checks_capacity_duplicate_credit_limit_and_schedule_and_creates_one_grade(): void
    {
        DB::table('courses')->where('id', 1)->update(['max_students' => 1]);
        $this->signIn(1);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->postJson('/api/student/registration/1')->assertUnprocessable();
        $this->postJson('/api/student/registration/3')->assertUnprocessable();
        config(['school.max_credits_per_semester' => 6]);
        $this->postJson('/api/student/registration/2')->assertUnprocessable();
        $this->signIn(2);
        $this->postJson('/api/student/registration/1')->assertUnprocessable();
        $this->assertDatabaseCount('enrollments', 1);
        $this->assertDatabaseCount('grades', 1);
        $this->signIn(1);
        $this->deleteJson('/api/student/registration/1')->assertOk();
        $this->assertDatabaseCount('grades', 0);
    }

    public function test_registration_blocks_missing_schedules_and_inactive_semesters(): void
    {
        DB::table('courses')->where('id', 1)->update(['start_period' => null]);
        DB::table('courses')->where('id', 2)->update(['semester_id' => 2]);
        $this->signIn(1);
        $this->getJson('/api/student/registration')->assertOk()->assertJsonPath('courses.0.registration.eligible', false);
        $this->postJson('/api/student/registration/1')->assertUnprocessable();
        $this->postJson('/api/student/registration/2')->assertUnprocessable();
        $this->assertDatabaseCount('enrollments', 0);
    }

    public function test_admin_rescheduling_checks_enrolled_students_even_with_different_teachers(): void
    {
        DB::table('courses')->where('id', 2)->update(['teacher_id' => 2]);
        $this->signIn(1);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->postJson('/api/student/registration/2')->assertCreated();
        $this->signIn(5);
        $section = ['code' => 'L2', 'subject_id' => 2, 'teacher_id' => 2, 'semester_id' => 1, 'max_students' => 2];
        $this->putJson('/api/courses/2', $section + ['day_of_week' => 2])->assertJsonValidationErrors(['start_period', 'end_period']);
        $this->putJson('/api/courses/2', $section + ['day_of_week' => 2, 'start_period' => 3, 'end_period' => 5])
            ->assertUnprocessable()->assertJsonPath('message', 'An enrolled student has a schedule conflict with section L1.');
        $this->assertDatabaseHas('courses', ['id' => 2, 'day_of_week' => 3]);
        $this->putJson('/api/courses/2', $section + ['day_of_week' => 2, 'start_period' => 4, 'end_period' => 6])->assertOk();
        $this->assertDatabaseHas('courses', ['id' => 2, 'day_of_week' => 2, 'start_period' => 4]);
    }

    public function test_teacher_cannot_submit_foreign_duplicate_or_incomplete_attendance(): void
    {
        $this->roster();
        $path = '/api/teacher/courses/1/attendance';
        $first = ['version' => 0, 'student_id' => 1, 'status' => 'present'];
        $other = ['version' => 0, 'student_id' => 99, 'status' => 'absent'];
        foreach ([[$first], [$first, $first], [$first, $other]] as $records) {
            $this->postJson($path, ['date' => '2026-10-12', 'records' => $records])->assertUnprocessable();
        }
        $this->signIn(4);
        $this->getJson('/api/teacher/courses/1')->assertForbidden();
        $this->postJson($path, ['date' => '2026-10-12', 'records' => [$first]])->assertForbidden();
        $this->signIn(1);
        $this->getJson('/api/reports/overview')->assertForbidden();
        $this->assertDatabaseCount('attendances', 0);
    }

    public function test_attendance_is_idempotent_and_exam_ban_uses_strict_threshold_at_five_dates(): void
    {
        $this->roster();
        $path = '/api/teacher/courses/1/attendance';
        foreach ([5, 12, 19, 26, 26] as $day) {
            $records = [
                ['version' => 0, 'student_id' => 1, 'status' => $day === 5 ? 'absent' : 'present'],
                ['version' => 0, 'student_id' => 2, 'status' => $day <= 12 ? 'absent' : 'late'],
            ];
            $this->postJson($path, ['date' => sprintf('2026-10-%02d', $day), 'records' => $records])->assertOk();
        }
        $this->getJson('/api/teacher/courses/1')->assertOk()->assertJsonPath('students.1.attendance.banned', false);
        foreach (['2026-08-31', '2026-11-16'] as $date) {
            $this->postJson($path, compact('date', 'records'))->assertUnprocessable();
        }
        $this->postJson($path, ['date' => '2026-11-02', 'records' => $records])->assertOk();
        $this->assertDatabaseCount('attendances', 10);
        $this->getJson('/api/teacher/courses/1')->assertOk()->assertJsonPath('students.0.attendance.banned', false)
            ->assertJsonPath('students.1.attendance.banned', true);
        $this->putJson('/api/teacher/courses/1/grades', ['grades' => [
            ['version' => 0, 'enrollment_id' => 1, 'midterm' => 7.5, 'final' => 8],
            ['version' => 0, 'enrollment_id' => 2, 'midterm' => 8, 'final' => 9],
        ]])->assertOk()->assertJsonPath('saved', 1)->assertJsonPath('errors.0.enrollment_id', 2);
        $this->assertDatabaseHas('grades', ['enrollment_id' => 1, 'letter' => 'B']);
        $this->assertDatabaseHas('grades', ['enrollment_id' => 2, 'final' => null]);
        $this->signIn(2);
        $this->getJson('/api/student/attendance')->assertOk()->assertJsonCount(5, 'items')
            ->assertJsonPath('sections.0.banned', true)->assertJsonPath('sections.0.missing', 0);
    }

    public function test_missing_or_duplicate_grade_fields_cannot_silently_erase_an_existing_score(): void
    {
        $this->roster();
        $path = '/api/teacher/courses/1/grades';
        $row = ['version' => 0, 'enrollment_id' => 1, 'midterm' => 7, 'final' => 9];
        $this->putJson($path, ['grades' => [$row]])->assertOk()->assertJsonPath('saved', 1);
        $this->putJson($path, ['grades' => [['version' => 0, 'enrollment_id' => 1, 'midterm' => 6]]])
            ->assertJsonValidationErrors('grades.0.final');
        $clear = ['version' => 1, 'enrollment_id' => 1, 'midterm' => null, 'final' => null];
        $this->putJson($path, ['grades' => [$row, $clear]])->assertUnprocessable();
        $this->assertDatabaseHas('grades', ['version' => 1, 'enrollment_id' => 1, 'midterm' => 7, 'final' => 9]);
        $this->putJson($path, ['grades' => [$clear]])->assertOk()->assertJsonPath('saved', 1);
        $this->assertDatabaseHas('grades', ['version' => 2, 'enrollment_id' => 1, 'midterm' => null, 'final' => null, 'total' => null]);
    }

    public function test_legacy_unmarked_dates_are_visible_and_do_not_become_absences(): void
    {
        $this->roster();
        DB::table('attendances')->insert(['student_id' => 1, 'course_id' => 1, 'date' => '2026-10-05', 'status' => 'absent']);
        $this->getJson('/api/teacher/courses/1/attendance?date=2026-10-05')->assertOk()->assertJsonPath('1.status', null);
        $this->signIn(2);
        $this->getJson('/api/student/attendance')->assertOk()->assertJsonCount(0, 'items')
            ->assertJsonPath('sections.0.missing', 1)->assertJsonPath('sections.0.absent', 0);
        DB::table('courses')->where('id', 3)->update(['day_of_week' => 4]);
        $this->artisan('portal:check')->expectsOutputToContain('Unmarked attendance entries = 1. Affected registrations = 1.')->assertSuccessful();
    }

    public function test_stale_scores_cannot_overwrite_another_session_and_history_is_restricted(): void
    {
        $this->roster();
        $course = '/api/teacher/courses/1';
        $write = fn (array $row) => $this->putJson($course.'/grades', ['grades' => [$row + ['enrollment_id' => 1]]]);
        $write(['midterm' => 7.5, 'final' => 8])->assertJsonValidationErrors('grades.0.version');
        $write(['version' => 0, 'midterm' => 7.5, 'final' => 8])->assertJsonPath('saved', 1);
        $this->getJson($course)->assertJsonPath('students.0.grade.version', 1);
        $write(['version' => 1, 'midterm' => 9, 'final' => 8])->assertJsonPath('saved', 1);
        $write(['version' => 1, 'midterm' => 7.5, 'final' => 10])->assertJsonPath('saved', 0)->assertJsonPath('errors.0.conflict', true);
        $this->assertDatabaseHas('grades', ['enrollment_id' => 1, 'version' => 2, 'midterm' => 9, 'final' => 8]);
        $write(['version' => 2, 'midterm' => 9, 'final' => 10])->assertJsonPath('saved', 1);
        $this->getJson($course.'/history')->assertOk()->assertJsonCount(3, 'data')
            ->assertJsonPath('data.0.changes.before.final', 8)->assertJsonPath('data.0.changes.after.final', 10)
            ->assertJsonPath('data.0.actor_id', 3);
        $this->signIn(4);
        $this->getJson($course.'/history')->assertForbidden();
        $this->getJson('/api/activity')->assertForbidden();
        $this->signIn(5);
        $this->getJson('/api/activity?action=Grades')->assertOk()->assertJsonCount(3, 'data');
        $this->getJson('/api/activity?action=Exam%20ban%20review')->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_attendance_prevents_withdrawal_and_cannot_invalidate_a_final_silently(): void
    {
        $this->roster();
        $course = '/api/teacher/courses/1';
        $records = [
            ['student_id' => 1, 'version' => 0, 'status' => 'absent'],
            ['student_id' => 2, 'version' => 0, 'status' => 'present'],
        ];
        $mark = fn (string $date, array $records) => $this->postJson($course.'/attendance', compact('date', 'records'));
        foreach (['05', '12', '19', '26'] as $day) {
            $mark('2026-10-'.$day, $records)->assertOk();
        }
        $scores = ['enrollment_id' => 1, 'version' => 0, 'midterm' => 7, 'final' => 10];
        $this->putJson($course.'/grades', ['grades' => [$scores]])->assertJsonPath('saved', 1);
        $records[0]['status'] = 'present';
        $mark('2026-10-05', $records)->assertConflict();
        $mark('2026-11-02', $records)->assertUnprocessable();
        $this->assertDatabaseCount('attendances', 8);
        $this->assertDatabaseCount('activity_log', 11);
        $scores['version'] = 1;
        $scores['final'] = null;
        $this->putJson($course.'/grades', ['grades' => [$scores]])->assertJsonPath('saved', 1);
        $mark('2026-11-02', $records)->assertOk();
        $this->getJson($course)->assertJsonPath('students.0.attendance.banned', true);
        $this->signIn(1);
        $this->deleteJson('/api/student/registration/1')->assertUnprocessable();
        $this->getJson('/api/student/grades')->assertJsonPath('gpa', null)->assertJsonPath('credits_earned', 0);
        $this->signIn(2);
        $this->deleteJson('/api/student/registration/1')->assertUnprocessable();
        $this->getJson('/api/student/registration')->assertJsonPath('courses.0.can_cancel', false);
        $this->signIn(5);
        $this->deleteJson('/api/courses/1/students/2')->assertUnprocessable();
        $this->deleteJson('/api/students/2')->assertConflict();
        $this->deleteJson('/api/courses/1')->assertConflict();
        $this->assertDatabaseCount('attendances', 10);
        $this->assertDatabaseCount('enrollments', 2);
    }

    public function test_password_change_keeps_only_current_session_and_locked_accounts_lose_access(): void
    {
        $user = User::findOrFail(1);
        $current = $user->createToken('here');
        $other = $user->createToken('other');
        $this->withToken($current->plainTextToken)->putJson('/api/password', [
            'current_password' => 'Initial123', 'password' => 'Changed123', 'password_confirmation' => 'Changed123',
        ])->assertOk();
        $this->assertDatabaseCount('personal_access_tokens', 1);
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $current->accessToken->id]);
        $this->app['auth']->forgetGuards();
        $this->withToken($other->plainTextToken)->getJson('/api/me')->assertUnauthorized();
        $this->app['auth']->forgetGuards();
        $this->withToken($current->plainTextToken)->getJson('/api/me')->assertOk();
        $user->update(['status' => 'inactive']);
        $this->app['auth']->forgetGuards();
        $this->withToken($current->plainTextToken)->getJson('/api/me')->assertUnauthorized();
    }

    public function test_legacy_exam_bans_are_held_for_review_without_erasing_the_original_grade(): void
    {
        $this->roster();
        DB::table('grades')->where('enrollment_id', 1)->update(['midterm' => 8, 'final' => 10, 'total' => 9.2, 'letter' => 'A']);
        foreach (['2026-10-05', '2026-10-12', '2026-10-19', '2026-10-26', '2026-11-02'] as $index => $date) {
            DB::table('attendances')->insert(['course_id' => 1, 'student_id' => 1, 'date' => $date, 'status' => $index < 2 ? 'absent' : 'present']);
        }
        $this->signIn(1);
        $this->getJson('/api/grade-review')->assertForbidden();
        $this->getJson('/api/student/grades')->assertOk()->assertJsonPath('gpa', null)->assertJsonPath('credits_earned', 0)
            ->assertJsonPath('semesters.0.courses.0.under_review', true)->assertJsonPath('semesters.0.courses.0.final', null);
        $this->getJson('/api/dashboard')->assertJsonPath('counts.credits', 0);
        $this->signIn(5);
        $this->getJson('/api/grade-review')->assertOk()->assertJsonPath('0.count', 1);
        $this->getJson('/api/teacher/courses/1')->assertOk()
            ->assertJsonPath('students.0.absence_dates', ['2026-10-12', '2026-10-05'])
            ->assertJsonPath('students.1.absence_dates', []);
        $this->getJson('/api/reports/overview')->assertJsonPath('summary.graded', 0);
        $this->assertDatabaseHas('grades', ['enrollment_id' => 1, 'final' => 10, 'total' => 9.2]);
        $this->postJson('/api/teacher/courses/1/attendance', ['date' => '2026-10-05', 'records' => [
            ['student_id' => 1, 'version' => 0, 'status' => 'present'],
            ['student_id' => 2, 'version' => 0, 'status' => 'present'],
        ]])->assertOk();
        $this->getJson('/api/grade-review')->assertExactJson([]);
        $this->getJson('/api/teacher/courses/1/history')->assertOk()->assertJsonCount(2, 'data')
            ->assertJsonPath('data.1.action', 'Attendance')->assertJsonPath('data.1.actor_id', 5)
            ->assertJsonPath('data.1.session_date', '2026-10-05')
            ->assertJsonPath('data.1.changes.before.status', 'absent')->assertJsonPath('data.1.changes.after.status', 'present');
        $this->getJson('/api/reports/overview')->assertJsonPath('summary.graded', 1);
        $this->signIn(1);
        $this->getJson('/api/student/grades')->assertJsonPath('gpa', 9.2)->assertJsonPath('credits_earned', 3);
    }

    public function test_prior_unmatched_attendance_does_not_count_or_reappear_on_registration(): void
    {
        DB::table('attendances')->insert(['course_id' => 1, 'student_id' => 1, 'date' => '2026-10-05', 'status' => 'absent']);
        $this->signIn(1);
        $this->getJson('/api/student/attendance')->assertJsonPath('summary.total', 0);
        $this->getJson('/api/dashboard')->assertJsonPath('counts.attendance_rate', null);
        $this->postJson('/api/student/registration/1')->assertUnprocessable();
        $this->signIn(2);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->getJson('/api/student/attendance')->assertJsonPath('sections.0.sessions', 0);
        $this->signIn(3);
        $this->getJson('/api/teacher/courses/1')->assertJsonPath('students.0.attendance.sessions', 0);
    }

    public function test_password_recovery_is_single_use_and_revokes_sessions(): void
    {
        Notification::fake();
        config(['app.frontend_url' => 'https://portal.example.org']);
        $user = User::findOrFail(1);
        $user->createToken('old');
        $unknown = $this->postJson('/api/forgot-password', ['email' => 'unknown@example.org'])->assertOk()->json();
        $this->postJson('/api/forgot-password', ['email' => $user->email])->assertExactJson($unknown);
        $this->postJson('/api/forgot-password', ['email' => $user->email])->assertExactJson($unknown);
        Notification::assertSentToTimes($user, ResetPassword::class, 1);
        $notification = Notification::sent($user, ResetPassword::class)->first();
        $url = $notification->toMail($user)->actionUrl;
        $this->assertStringStartsWith('https://portal.example.org/reset-password#', $url);
        parse_str(parse_url($url, PHP_URL_FRAGMENT), $link);
        $credentials = $link + ['password' => 'NewStrong567', 'password_confirmation' => 'NewStrong567'];
        $this->postJson('/api/reset-password', ['password_confirmation' => 'different'] + $credentials)
            ->assertJsonValidationErrors('password');
        $this->postJson('/api/reset-password', $credentials)->assertOk();
        $this->assertTrue(Hash::check('NewStrong567', $user->fresh()->password));
        $this->assertDatabaseCount('personal_access_tokens', 0);
        $this->assertDatabaseCount('password_reset_tokens', 0);
        $this->postJson('/api/reset-password', $credentials)->assertJsonValidationErrors('token');
        $this->assertDatabaseHas('activity_log', ['action' => 'Password reset', 'actor_id' => 1, 'changes' => null]);
    }

    public function test_expired_links_and_locked_accounts_cannot_reset_and_guests_can_request_help(): void
    {
        Notification::fake();
        $user = User::findOrFail(2);
        $credentials = ['email' => $user->email, 'token' => Password::createToken($user),
            'password' => 'NextPass456', 'password_confirmation' => 'NextPass456'];
        $this->travel(61)->minutes();
        $this->postJson('/api/reset-password', $credentials)->assertJsonValidationErrors('token');
        $credentials['token'] = Password::createToken($user);
        $user->update(['status' => 'inactive']);
        $this->postJson('/api/forgot-password', ['email' => $user->email])->assertOk();
        Notification::assertNothingSent();
        $this->postJson('/api/reset-password', $credentials)->assertJsonValidationErrors('token');
        $this->assertDatabaseCount('password_reset_tokens', 0);
        $this->postJson('/api/account-support', [])->assertJsonValidationErrors(['name', 'message', 'email']);
        $this->postJson('/api/account-support', ['name' => 'Test', 'email' => $user->email, 'message' => 'Locked out', 'is_read' => true])->assertCreated();
        $this->assertDatabaseHas('contact_messages', ['subject' => 'Account access support', 'message' => 'Locked out', 'is_read' => null]);
        $this->getJson('/api/manage/messages')->assertUnauthorized();
    }

    public function test_upgrade_preserves_legacy_records_and_can_be_repeated(): void
    {
        DB::table('courses')->where('id', 3)->update(['day_of_week' => 4]);
        DB::table('enrollments')->insert(['student_id' => 1, 'course_id' => 1, 'enrolled_at' => '2026-10-05']);
        $row = DB::table('enrollments')->first();
        $users = DB::table('users')->orderBy('id')->get();
        $this->artisan('portal:upgrade')->assertSuccessful();
        $this->artisan('portal:upgrade')->assertSuccessful();
        $this->assertEquals($row, DB::table('enrollments')->first());
        $this->assertEquals($users, DB::table('users')->orderBy('id')->get());
        $this->artisan('portal:check')->expectsOutputToContain('no historical class or credit data')->assertSuccessful();
        $this->signIn(1);
        $this->getJson('/api/student/grades')->assertOk()->assertJsonPath('semesters.0.registered_credits', 3);
    }

    public function test_history_review_and_activity_require_authentication(): void
    {
        foreach (['/api/activity', '/api/grade-review', '/api/teacher/courses/1/history'] as $path) {
            $this->getJson($path)->assertUnauthorized();
        }
    }

    public function test_staging_demo_accounts_can_register_grade_and_review_the_history(): void
    {
        $this->app->detectEnvironment(fn () => 'staging');
        config(['demo.enabled' => true]);
        foreach ([
            1 => ['sv0001@school.test', 'student'],
            3 => ['gv001@school.test', 'teacher'],
            5 => ['admin1@school.test', 'admin'],
        ] as $id => [$email, $role]) {
            $credentials = ['email' => $email, 'password' => 'password'];
            User::findOrFail($id)->update($credentials);
            $login = $this->postJson('/api/login', $credentials)
                ->assertOk()->assertJsonPath('user.role', $role)->assertJsonPath('user.is_demo', true);
            $token = $login->json('token');
            $this->withToken($token)->getJson('/api/me')->assertOk()
                ->assertJsonPath('email', $email)->assertJsonPath('role', $role)->assertJsonPath('is_demo', true);

            if ($role === 'student') {
                $this->postJson('/api/student/registration/1')->assertCreated();
                $this->getJson('/api/student/registration')->assertOk()->assertJsonPath('credits', 3);
            } elseif ($role === 'teacher') {
                $this->putJson('/api/teacher/courses/1/grades', ['grades' => [[
                    'version' => 0, 'enrollment_id' => 1, 'midterm' => 7, 'final' => 8,
                ]]])->assertOk()->assertJsonPath('saved', 1);
                $this->getJson('/api/teacher/courses/1/history')->assertOk()
                    ->assertJsonPath('data.0.action', 'Grades')->assertJsonPath('data.0.changes.after.version', 1);
            } else {
                $this->getJson('/api/activity?action=Grades')->assertOk()
                    ->assertJsonPath('data.0.actor_id', 3)->assertJsonPath('data.0.course_id', 1);
                $this->getJson('/api/grade-review')->assertOk()->assertJsonCount(0);
            }

            $this->postJson('/api/logout')->assertOk();
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson('/api/me')->assertUnauthorized();
            $this->app['auth']->forgetGuards();
            $this->withoutToken();
        }
    }

    public function test_production_rejects_demo_logins_tokens_and_commands_and_reports_sample_data(): void
    {
        $user = User::findOrFail(5);
        $old = $user->createToken('development');
        $this->app->detectEnvironment(fn () => 'production');
        $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Initial123'])
            ->assertJsonValidationErrors('email');
        $this->withToken($old->plainTextToken)->getJson('/api/me')->assertUnauthorized();
        $this->artisan('demo:populate', ['--preview' => true])->assertFailed();
        $this->artisan('demo:reset')->assertFailed();
        $this->artisan('portal:check', ['--production' => true])
            ->expectsOutputToContain('Sample accounts remain')->assertFailed();
        $this->assertDatabaseCount('users', 5);
    }

    public function test_fresh_installation_can_create_one_school_administrator_without_demo_accounts(): void
    {
        DB::table('users')->where('role', 'admin')->delete();
        $setup = fn (string $email) => $this->artisan('portal:first-admin')
            ->expectsQuestion('Administrator name', 'Campus admin')
            ->expectsQuestion('School email', $email)
            ->expectsQuestion('Password', 'FirstAdmin123')
            ->expectsQuestion('Confirm password', 'FirstAdmin123');
        $setup('one@school.test')->assertFailed();
        $setup('admin@college.example')->assertSuccessful();
        $this->artisan('portal:first-admin')->assertFailed();
        $admin = User::where('role', 'admin')->sole();
        $this->assertTrue(Hash::check('FirstAdmin123', $admin->password));
        $this->assertDatabaseHas('activity_log', ['actor_id' => $admin->id, 'action' => 'First administrator created']);
        $this->postJson('/api/login', ['email' => $admin->email, 'password' => 'FirstAdmin123'])
            ->assertOk()->assertJsonPath('user.role', 'admin');
    }

    public function test_admin_must_set_a_password_on_creation_and_can_edit_without_resetting_it(): void
    {
        $this->signIn(5);
        $data = ['student_code' => 'S3', 'class_id' => 1, 'name' => 'Third', 'email' => 'third@school.test', 'gender' => 'other'];
        $this->postJson('/api/students', $data)->assertJsonValidationErrors('password');
        $this->postJson('/api/students', $data + ['password' => 'password'])->assertJsonValidationErrors('password');
        $this->postJson('/api/students', $data + ['password' => 'GoodPass123'])->assertCreated();
        $user = User::where('email', $data['email'])->firstOrFail();
        $user->createToken('other');
        $this->putJson('/api/students/3', $data)->assertOk();
        $this->assertDatabaseCount('personal_access_tokens', 1);
        $this->putJson('/api/students/3', $data + ['status' => 'inactive'])->assertOk();
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_credit_changes_and_class_transfers_cannot_rewrite_an_old_transcript_or_report(): void
    {
        $this->signIn(1);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->postJson('/api/student/registration/2')->assertCreated();
        $this->signIn(3);
        foreach ([1 => 10, 2 => 3] as $id => $score) {
            $this->putJson("/api/teacher/courses/{$id}/grades", ['grades' => [
                ['enrollment_id' => $id, 'midterm' => $score, 'final' => $score, 'version' => 0],
            ]])->assertOk()->assertJsonPath('saved', 1);
        }
        $this->travelTo(now()->setDate(2027, 2, 15)->midDay());
        $this->getJson('/api/teacher/courses/1')->assertJsonPath('locked', true);
        $this->signIn(5);
        $this->putJson('/api/subjects/1', [
            'code' => 'A', 'name' => 'Algorithms', 'credits' => 6, 'department_id' => 1,
        ])->assertOk();
        DB::table('classes')->insert(['id' => 2, 'department_id' => 1, 'name' => 'Class 2', 'code' => 'C2']);
        $this->putJson('/api/students/1', [
            'name' => 'User 1', 'email' => 'user1@school.test', 'student_code' => 'S1', 'gender' => 'other', 'class_id' => 2,
        ])->assertOk();
        require database_path('updates/2026_12_15_enrollment_history.php');
        $this->getJson('/api/reports/overview?semester_id=1&class_id=1')->assertOk()
            ->assertJsonPath('summary.graded', 2)->assertJsonPath('top_students.0.class', 'C1')->assertJsonPath('top_students.0.gpa', 6);
        $this->getJson('/api/reports/overview?semester_id=1&class_id=2')->assertOk()->assertJsonPath('summary.graded', 0);
        DB::table('classes')->where('id', 1)->update(['code' => 'Renamed']);
        $this->getJson('/api/reports/overview?semester_id=1')->assertOk()->assertJsonPath('class_options.0.code', 'C1');
        $data = app(\App\Contracts\Services\TeacherPortalServiceInterface::class)
            ->course(User::findOrFail(5), \App\Models\Course::findOrFail(1));
        $this->view('pdf.gradesheet', $data + ['generatedAt' => '15/02/2027'])
            ->assertSee('<td>C1</td>', false)->assertSee('<td class="c">3</td>', false)->assertDontSee('C2');
        $this->get('/api/teacher/courses/1/export')->assertOk()->assertHeader('Content-Type', 'application/pdf');
        $this->get('/api/reports/export?semester_id=1&class_id=1')->assertOk()->assertHeader('Content-Type', 'application/pdf');
        $this->signIn(1);
        $this->getJson('/api/student/grades')->assertOk()->assertJsonPath('gpa', 6)->assertJsonPath('credits_earned', 3)
            ->assertJsonPath('semesters.0.registered_credits', 7)->assertJsonPath('semesters.0.courses.0.class_code', 'C1');
        $this->get('/api/student/grades/export')->assertOk()->assertHeader('Content-Type', 'application/pdf');
    }

    public function test_attendance_roster_and_bans_use_the_individual_enrollment_date(): void
    {
        $this->travelTo(now()->setDate(2026, 9, 7)->midDay());
        $this->signIn(1);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->travelTo(now()->setDate(2026, 11, 15)->midDay());
        $this->signIn(2);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->signIn(3);
        $path = '/api/teacher/courses/1/attendance';
        $first = ['student_id' => 1, 'version' => 0, 'status' => 'present'];
        $late = ['student_id' => 2, 'version' => 0, 'status' => 'absent'];
        $this->getJson($path.'?date=2026-10-05')->assertOk()->assertJsonCount(1)->assertJsonPath('0.student_id', 1);
        foreach (['2026-10-05', '2026-10-12', '2026-10-19', '2026-10-26', '2026-11-02'] as $date) {
            $this->postJson($path, ['date' => $date, 'records' => [$first, $late]])->assertUnprocessable();
            $this->postJson($path, ['date' => $date, 'records' => [$first]])->assertOk();
            DB::table('attendances')->insert(['course_id' => 1, 'student_id' => 2, 'date' => $date, 'status' => 'absent']);
        }
        $this->travelTo(now()->setDate(2026, 11, 24)->midDay());
        foreach (['2026-11-16', '2026-11-23'] as $date) {
            $this->postJson($path, ['date' => $date, 'records' => [$first, $late]])->assertOk();
        }
        $this->getJson('/api/teacher/courses/1')->assertOk()->assertJsonPath('students.0.attendance.sessions', 7)
            ->assertJsonPath('students.1.attendance.sessions', 2)->assertJsonPath('students.1.attendance.banned', false)
            ->assertJsonPath('students.1.absence_dates', ['2026-11-23', '2026-11-16']);
        $this->putJson('/api/teacher/courses/1/grades', ['grades' => [
            ['enrollment_id' => 2, 'midterm' => 6, 'final' => 8, 'version' => 0],
        ]])->assertJsonPath('saved', 1);
        $this->signIn(2);
        $this->getJson('/api/student/attendance')->assertOk()->assertJsonPath('summary.total', 2)
            ->assertJsonPath('sections.0.sessions', 2)->assertJsonPath('sections.0.missing', 0)
            ->assertJsonPath('sections.0.banned', false);
        $this->getJson('/api/student/grades')->assertJsonPath('gpa', 7.2);
        $this->signIn(5);
        $this->getJson('/api/grade-review')->assertExactJson([]);
        $this->artisan('portal:check')->expectsOutputToContain('5 attendance marks before enrollment')->assertFailed();
    }

    public function test_registration_requires_an_active_window_even_when_the_current_flag_is_stale(): void
    {
        $this->signIn(1);
        $this->travelTo(now()->setDate(2026, 8, 31)->midDay());
        $this->postJson('/api/student/registration/1')->assertUnprocessable();
        $this->travelTo(now()->setDate(2027, 1, 15)->midDay());
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->travelTo(now()->setDate(2027, 2, 15)->midDay());
        $this->getJson('/api/student/registration')->assertJsonPath('semester', null);
        $this->postJson('/api/student/registration/2')->assertUnprocessable();
        $this->deleteJson('/api/student/registration/1')->assertUnprocessable();
        $this->signIn(5);
        $this->getJson('/api/courses/2')->assertOk()->assertJsonPath('registration_closed', true);
        $this->postJson('/api/courses/2/students', ['student_id' => 1])->assertUnprocessable();
    }

    public function test_school_clock_and_semester_edits_protect_the_actual_class_session(): void
    {
        $this->travelTo(\Illuminate\Support\Carbon::parse('2026-11-15 23:30:00', 'UTC'));
        $this->signIn(1);
        $this->postJson('/api/student/registration/1')->assertCreated();
        $this->assertSame('2026-11-16', \App\Models\Enrollment::firstOrFail()->enrolled_at->toDateString());
        $this->signIn(3);
        $this->getJson('/api/teacher/courses/1')->assertJsonPath('school_today', '2026-11-16');
        $path = '/api/teacher/courses/1/attendance';
        $records = [['student_id' => 1, 'version' => 0, 'status' => 'present']];
        $this->postJson($path, ['date' => '2026-11-16', 'records' => $records])->assertOk();
        $this->travel(8)->days();
        $this->postJson($path, ['date' => '2026-11-17', 'records' => $records])->assertUnprocessable();
        $this->postJson($path, ['date' => '2026-11-23', 'records' => $records])->assertOk();
        $this->signIn(5);
        $term = ['name' => 'Current', 'academic_year' => '2026', 'term' => 1, 'is_current' => true];
        $this->putJson('/api/semesters/1', $term + ['start_date' => '2026-09-01', 'end_date' => '2026-11-22'])->assertUnprocessable();
        $this->putJson('/api/semesters/1', $term + ['start_date' => '2026-11-17', 'end_date' => '2027-01-15'])->assertUnprocessable();
        $this->putJson('/api/semesters/1', $term + ['start_date' => '2026-09-01', 'end_date' => '2027-01-16'])->assertOk();
        $this->assertDatabaseCount('attendances', 2);
    }

    public function test_teacher_with_a_future_assignment_cannot_be_locked_until_reassigned(): void
    {
        $this->signIn(5);
        DB::table('semesters')->insert([
            'id' => 3, 'name' => 'Next', 'academic_year' => '2027', 'is_current' => false,
            'start_date' => '2027-02-01', 'end_date' => '2027-06-15',
        ]);
        DB::table('courses')->where('id', 2)->update(['teacher_id' => 2, 'semester_id' => 3]);
        $update = ['name' => 'User 4', 'email' => 'user4@school.test', 'teacher_code' => 'T2',
            'department_id' => 1, 'status' => 'inactive'];
        $this->putJson('/api/teachers/2', $update)->assertUnprocessable();
        $this->assertDatabaseHas('users', ['id' => 4, 'status' => 'active']);
        DB::table('courses')->where('id', 2)->update(['teacher_id' => 1]);
        $this->putJson('/api/teachers/2', $update)->assertOk();
    }

    public function test_inactive_teacher_cannot_be_assigned_or_receive_registrations(): void
    {
        $this->signIn(5);
        $this->putJson('/api/teachers/2', ['name' => 'User 4', 'email' => 'user4@school.test', 'teacher_code' => 'T2',
            'department_id' => 1, 'status' => 'inactive'])->assertOk();
        $course = ['code' => 'L4', 'subject_id' => 3, 'teacher_id' => 2, 'semester_id' => 1,
            'day_of_week' => 6, 'start_period' => 1, 'end_period' => 3, 'max_students' => 20];
        $this->postJson('/api/courses', $course)->assertUnprocessable();
        $this->putJson('/api/courses/1', $course)->assertUnprocessable();
        $this->postJson('/api/classes', ['code' => 'B', 'name' => 'Class B', 'department_id' => 1, 'homeroom_teacher_id' => 2])
            ->assertUnprocessable()->assertJsonPath('message', 'Select a homeroom teacher with an active account.');
        DB::table('courses')->where('id', 1)->update(['teacher_id' => 2]);
        $this->signIn(1);
        $this->getJson('/api/student/registration')->assertOk()->assertJsonPath('courses.0.registration.eligible', false);
        $this->postJson('/api/student/registration/1')->assertUnprocessable();
    }
}
