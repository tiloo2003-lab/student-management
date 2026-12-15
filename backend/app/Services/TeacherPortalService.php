<?php

namespace App\Services;

use App\Contracts\Repositories\ActivityRepositoryInterface;
use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Contracts\Repositories\EnrollmentRepositoryInterface;
use App\Contracts\Repositories\GradeRepositoryInterface;
use App\Contracts\Repositories\SchoolClassRepositoryInterface;
use App\Contracts\Repositories\SemesterRepositoryInterface;
use App\Contracts\Repositories\TeacherRepositoryInterface;
use App\Contracts\Services\TeacherPortalServiceInterface;
use App\Contracts\Support\TransactionInterface;
use App\Models\Course;
use App\Models\Enrollment;
use App\Models\User;
use App\Support\AttendanceSummary;
use App\Support\GradeCalculator;
use App\Support\SchoolCalendar;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Collection;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class TeacherPortalService implements TeacherPortalServiceInterface
{
    public function __construct(
        private CourseRepositoryInterface $courses,
        private EnrollmentRepositoryInterface $enrollments,
        private GradeRepositoryInterface $grades,
        private AttendanceRepositoryInterface $attendances,
        private ActivityRepositoryInterface $activity,
        private TeacherRepositoryInterface $teachers,
        private SemesterRepositoryInterface $semesters,
        private SchoolClassRepositoryInterface $classes,
        private TransactionInterface $transaction,
    ) {
    }

    public function courses(User $user, ?int $semesterId): Collection
    {
        if ($user->role !== 'teacher') {
            return $this->courses->forPortal(null, $semesterId);
        }

        $teacherId = $this->teacherIdOf($user);

        return $teacherId ? $this->courses->forPortal($teacherId, $semesterId) : collect();
    }

    public function homeroomClasses(User $user): Collection
    {
        $teacherId = $this->teacherIdOf($user);

        return $teacherId ? $this->classes->forHomeroomTeacher($teacherId) : collect();
    }

    public function course(User $user, Course $course): array
    {
        $this->ensureOwns($user, $course);

        $summary = $this->attendances->courseSummary($course->id);
        $absenceDates = $this->attendances->absenceDates($course->id);
        $students = $this->enrollments->forCourse($course->id)
            ->sortBy(fn ($e) => $e->student->student_code)
            ->values()
            ->map(fn ($e) => $e->toArray() + [
                'attendance' => $this->attendanceInfo($e->student_id, $summary),
                'absence_dates' => $absenceDates[$e->student_id] ?? [],
            ]);

        return [
            'course' => $this->courses->loadDetails($course),
            'students' => $students,
            'locked' => $this->isLockedFor($user, $course),
            'school_today' => SchoolCalendar::today(),
            'rules' => [
                'grade_lock_days' => (int) config('school.grade_lock_days'),
                'absence_ratio_limit' => (float) config('school.absence_ratio_limit'),
                'min_sessions_for_ban' => (int) config('school.min_sessions_for_ban'),
            ],
        ];
    }

    public function history(User $user, Course $course): LengthAwarePaginator
    {
        $this->ensureOwns($user, $course);

        return $this->activity->history($course->id, null);
    }

    public function saveGrades(User $user, Course $course, array $rows): array
    {
        return $this->transaction->run(function () use ($user, $course, $rows) {
            $course = $this->courses->lockForEnrollment($course->id);
            $this->ensureOwns($user, $course);
            $this->ensureNotLocked($user, $course);
            $enrollments = $this->enrollments->forCourse($course->id)->keyBy('id');
            $summary = $this->attendances->courseSummary($course->id);
            $saved = 0;
            $errors = [];

            foreach ($rows as $row) {
                $enrollment = $enrollments->get($row['enrollment_id']);

                if (! $enrollment) {
                    $errors[] = ['enrollment_id' => $row['enrollment_id'], 'message' => 'This student does not belong to this course section.'];
                    continue;
                }

                if (($enrollment->grade?->version ?? 0) !== $row['version']) {
                    $errors[] = [
                        'enrollment_id' => $enrollment->id,
                        'student_code' => $enrollment->student->student_code,
                        'conflict' => true,
                        'message' => 'Scores changed in another session. Compare your draft with the saved scores.',
                    ];
                    continue;
                }

                try {
                    $this->applyGrade($user, $enrollment, $summary, $row['midterm'], $row['final']);
                    $saved++;
                } catch (UnprocessableEntityHttpException $e) {
                    $errors[] = [
                        'enrollment_id' => $enrollment->id,
                        'student_code' => $enrollment->student->student_code,
                        'name' => $enrollment->student->user->name,
                        'message' => $e->getMessage(),
                    ];
                }
            }

            return ['saved' => $saved, 'errors' => $errors];
        });
    }

    private function applyGrade(User $user, Enrollment $enrollment, array $summary, ?float $midterm, ?float $final): void
    {
        if ($final !== null && $midterm === null) {
            throw new UnprocessableEntityHttpException('The midterm score must be entered before the final score.');
        }

        if ($final !== null) {
            $info = $this->attendanceInfo($enrollment->student_id, $summary);
            if ($info['banned']) {
                $limit = (int) round((float) config('school.absence_ratio_limit') * 100);
                throw new UnprocessableEntityHttpException(
                    "Absent {$info['absent']}/{$info['sessions']} sessions (over {$limit}%): banned from the exam, so no final score can be entered."
                );
            }
        }

        $midterm = $midterm !== null ? round($midterm, 2) : null;
        $final = $final !== null ? round($final, 2) : null;
        $total = GradeCalculator::total($midterm, $final);

        $previous = $enrollment->grade;
        if ($midterm === $previous?->midterm && $final === $previous?->final) {
            return;
        }

        $updated = $this->grades->upsert($enrollment->id, [
            'version' => ($previous?->version ?? 0) + 1,
            'midterm' => $midterm,
            'final' => $final,
            'total' => $total,
            'letter' => GradeCalculator::letter($total),
        ]);
        $fields = ['midterm', 'final', 'total', 'letter', 'version'];
        $this->activity->record($user, 'Grades', $enrollment, [
            'before' => $previous?->only($fields),
            'after' => $updated->only($fields),
        ]);
    }

    public function attendance(User $user, Course $course, string $date): Collection
    {
        $this->ensureOwns($user, $course);

        $records = $this->attendances->forCourseOnDate($course->id, $date)->keyBy('student_id');

        return $this->enrollments->forCourseWithNames($course->id)
            ->filter(fn (Enrollment $enrollment): bool => $enrollment->effectiveOn($date))
            ->map(fn ($e) => [
                'student_id' => $e->student_id,
                'student_code' => $e->student->student_code,
                'name' => $e->student->user->name,
                'version' => $records[$e->student_id]->version ?? 0,
                'status' => $records[$e->student_id]->status ?? null,
                'note' => $records[$e->student_id]->note ?? null,
            ])
            ->sortBy('student_code')
            ->values();
    }

    public function saveAttendance(User $user, Course $course, string $date, array $records): void
    {
        $this->transaction->run(function () use ($user, $course, $date, $records) {
            $course = $this->courses->lockForEnrollment($course->id);
            $this->ensureOwns($user, $course);
            $this->ensureNotLocked($user, $course);
            $this->assertDateInSemester($course, $date);
            $roster = $this->enrollments->forCourse($course->id)
                ->filter(fn (Enrollment $enrollment): bool => $enrollment->effectiveOn($date))
                ->keyBy('student_id');
            $valid = $roster->keys()->all();
            $submitted = array_column($records, 'student_id');
            if (count($valid) !== count($submitted) || array_diff($valid, $submitted)) {
                throw new UnprocessableEntityHttpException('Include only students registered on this date, once each. Reload the roster and try again.');
            }

            $alreadyPending = $this->grades->pendingReview([$course->id]);
            $existing = $this->attendances->forCourseOnDate($course->id, $date)->keyBy('student_id');
            foreach ($records as $record) {
                $studentId = $record['student_id'];
                $enrollment = $roster->get($studentId);
                $previous = $existing->get($studentId);
                $note = $record['note'] ?? null;
                if ($previous?->status === $record['status'] && $previous?->note === $note) {
                    continue;
                }
                if (($previous?->version ?? 0) !== (int) $record['version']) {
                    throw new ConflictHttpException("Attendance changed for {$enrollment->student->student_code}. Reload the roster and review the latest records.");
                }
                $version = (int) $record['version'] + 1;
                $this->attendances->record($course->id, $studentId, $date, $record['status'], $note, $version);
                $this->activity->record($user, 'Attendance', $enrollment, [
                    'before' => $previous?->only(['status', 'note', 'version']),
                    'after' => ['status' => $record['status'], 'note' => $note, 'version' => $version],
                ], $date);
            }

            // A new class date may put another student over the minimum session count.
            $summary = $this->attendances->courseSummary($course->id);
            $conflicts = $roster->filter(fn ($e) => ! $alreadyPending->has($e->id) && $e->grade?->final !== null
                && $this->attendanceInfo($e->student_id, $summary)['banned']);
            if ($conflicts->isNotEmpty()) {
                $codes = $conflicts->pluck('student.student_code')->implode(', ');
                throw new UnprocessableEntityHttpException("No attendance saved. An exam ban conflicts with a final score for {$codes}. Check the marks or clear the final score in Grades first.");
            }
        });
    }

    private function attendanceInfo(int $studentId, array $summary): array
    {
        return AttendanceSummary::forStudent($summary['sessions'][$studentId] ?? 0, $summary['students'][$studentId] ?? []);
    }

    private function assertDateInSemester(Course $course, string $date): void
    {
        $semester = $this->semesters->findOrFail($course->semester_id);
        $day = SchoolCalendar::date($date);

        if ($date > SchoolCalendar::today()) {
            throw new UnprocessableEntityHttpException('Attendance cannot be taken for a future date.');
        }
        if ($date < $semester->start_date->toDateString() || $date > $semester->end_date->toDateString()) {
            throw new UnprocessableEntityHttpException('The attendance date is outside the semester.');
        }
        if ($course->day_of_week && $day->dayOfWeekIso + 1 !== (int) $course->day_of_week) {
            throw new UnprocessableEntityHttpException('Select a scheduled class day for this section.');
        }
    }

    private function isLockedFor(User $user, Course $course): bool
    {
        if ($user->role !== 'teacher') {
            return false;
        }

        $semester = $this->semesters->findOrFail($course->semester_id);
        return SchoolCalendar::gradingClosed($semester->end_date->toDateString());
    }

    private function ensureNotLocked(User $user, Course $course): void
    {
        if ($this->isLockedFor($user, $course)) {
            $days = (int) config('school.grade_lock_days');
            throw new AccessDeniedHttpException("Data is locked because the semester ended more than {$days} days ago. Please contact an administrator.");
        }
    }

    private function teacherIdOf(User $user): ?int
    {
        return $this->teachers->findByUserId($user->id)?->id;
    }

    private function ensureOwns(User $user, Course $course): void
    {
        if ($user->role !== 'teacher') {
            return;
        }

        if ($course->teacher_id !== $this->teacherIdOf($user)) {
            throw new AccessDeniedHttpException('You are not in charge of this course section.');
        }
    }
}
