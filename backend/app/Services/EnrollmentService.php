<?php

namespace App\Services;

use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Contracts\Repositories\EnrollmentRepositoryInterface;
use App\Contracts\Repositories\GradeRepositoryInterface;
use App\Contracts\Repositories\StudentRepositoryInterface;
use App\Contracts\Services\EnrollmentServiceInterface;
use App\Contracts\Support\TransactionInterface;
use App\Models\Course;
use App\Models\Enrollment;
use App\Support\GradeCalculator;
use App\Support\Schedule;
use App\Support\SchoolCalendar;
use Illuminate\Support\Collection;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class EnrollmentService implements EnrollmentServiceInterface
{
    public function __construct(
        private AttendanceRepositoryInterface $attendances,
        private EnrollmentRepositoryInterface $enrollments,
        private GradeRepositoryInterface $grades,
        private CourseRepositoryInterface $courses,
        private StudentRepositoryInterface $students,
        private TransactionInterface $transaction,
    ) {
    }

    public function evaluate(int $studentId, Course $course, ?Collection $history = null): array
    {
        $history ??= $this->enrollments->forStudent($studentId);

        if ($history->contains(fn ($e) => $e->course_id === $course->id)) {
            return ['eligible' => false, 'registered' => true, 'reasons' => ['You are already registered for this course section.']];
        }

        $reasons = [];
        if ($course->teacher?->user?->status !== 'active') {
            $reasons[] = 'The assigned teacher is inactive. Contact the school.';
        }
        $sameSemester = $history->filter(fn ($e) => $e->course->semester_id === $course->semester_id);

        $enrolled = $course->enrollments_count ?? $this->enrollments->countForCourse($course->id);
        if ($enrolled >= $course->max_students) {
            $reasons[] = 'This course section is full.';
        }

        if ($sameSemester->contains(fn ($e) => $e->course->subject_id === $course->subject_id)) {
            $reasons[] = 'You are already registered for this subject in another section this semester.';
        }

        if ($history->contains(fn ($e) => $e->course->subject_id === $course->subject_id && $e->under_review)) {
            $reasons[] = 'A previous result for this subject is under review. Contact the school before registering.';
        }

        $passed = $history->first(
            fn ($e) => $e->course->subject_id === $course->subject_id && GradeCalculator::passed($e->grade?->total)
        );
        if ($passed) {
            $reasons[] = "You already passed this subject with a score of {$passed->grade->total} and cannot retake it.";
        }

        if (! Schedule::isComplete($course) || $sameSemester->contains(fn ($e) => ! Schedule::isComplete($e->course))) {
            $reasons[] = 'A section has an incomplete schedule. Please contact an administrator before registering.';
        }

        $conflict = $sameSemester->first(fn ($e) => Schedule::conflicts($e->course, $course));
        if ($conflict) {
            $reasons[] = "Schedule conflict with section {$conflict->course->code} ({$conflict->course->subject->name}).";
        }

        $max = (int) config('school.max_credits_per_semester');
        $used = (int) $sameSemester->sum(fn ($e) => $e->credits());
        if ($used + (int) $course->subject->credits > $max) {
            $reasons[] = "Exceeds the limit of {$max} credits per semester (currently registered: {$used} credits).";
        }

        return ['eligible' => $reasons === [], 'registered' => false, 'reasons' => $reasons];
    }

    public function enroll(int $studentId, Course $course, bool $currentOnly = false): Enrollment
    {
        return $this->transaction->run(function () use ($studentId, $course, $currentOnly) {
            // Lock both rows before the first consistent read, including the seat count.
            $this->students->lockForEnrollment($studentId);
            $course = $this->courses->lockForEnrollment($course->id);
            if ($currentOnly && ! $course->semester->registrationOpen()) {
                throw new UnprocessableEntityHttpException('You can only register for course sections in the current semester.');
            }

            if ($course->semester->end_date->toDateString() < SchoolCalendar::today()) {
                throw new UnprocessableEntityHttpException('Registration has closed for this semester.');
            }

            $result = $this->evaluate($studentId, $course);
            if (! $result['eligible']) {
                throw new UnprocessableEntityHttpException($result['reasons'][0]);
            }

            if (in_array($course->id, $this->attendances->recordedCourseIds($studentId))) {
                throw new UnprocessableEntityHttpException('Prior attendance needs to be reviewed by the school before re-enrollment.');
            }

            $student = $this->students->findOrFail($studentId);
            $enrollment = $this->enrollments->create([
                'student_id' => $studentId,
                'course_id' => $course->id,
                'enrolled_at' => max(SchoolCalendar::today(), $course->semester->start_date->toDateString()),
                'credits_at_enrollment' => $course->subject->credits,
                'class_id_at_enrollment' => $student->class_id,
                'class_code_at_enrollment' => $student->schoolClass->code,
            ]);
            $this->grades->create(['enrollment_id' => $enrollment->id]);

            return $enrollment;
        });
    }

    public function withdraw(int $studentId, Course $course, bool $currentOnly, ?int $enrollmentId = null): void
    {
        $this->transaction->run(function () use ($studentId, $course, $currentOnly, $enrollmentId) {
            $this->students->lockForEnrollment($studentId);
            $course = $this->courses->lockForEnrollment($course->id);
            $enrollment = $this->enrollments->findForStudentAndCourse($studentId, $course->id);
            if (! $enrollment || ($enrollmentId !== null && $enrollment->id !== $enrollmentId)) {
                throw new NotFoundHttpException('No matching registration for this course section.');
            }
            if ($currentOnly && ! $course->semester->registrationOpen()) {
                throw new UnprocessableEntityHttpException('Registration cannot be cancelled for a semester that has ended.');
            }
            if ($enrollment->grade?->midterm !== null || $enrollment->grade?->final !== null) {
                throw new UnprocessableEntityHttpException('This registration already has grades and cannot be removed.');
            }

            if (in_array($course->id, $this->attendances->recordedCourseIds($studentId))) {
                throw new UnprocessableEntityHttpException('Attendance has been recorded. This registration cannot be removed.');
            }

            $this->enrollments->delete($enrollment);
        });
    }
}
