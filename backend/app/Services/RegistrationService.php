<?php

namespace App\Services;

use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Contracts\Repositories\EnrollmentRepositoryInterface;
use App\Contracts\Repositories\SemesterRepositoryInterface;
use App\Contracts\Repositories\StudentRepositoryInterface;
use App\Contracts\Services\EnrollmentServiceInterface;
use App\Contracts\Services\RegistrationServiceInterface;
use App\Models\Course;
use App\Models\Student;
use App\Models\User;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

class RegistrationService implements RegistrationServiceInterface
{
    public function __construct(
        private AttendanceRepositoryInterface $attendances,
        private StudentRepositoryInterface $students,
        private CourseRepositoryInterface $courses,
        private EnrollmentRepositoryInterface $enrollments,
        private SemesterRepositoryInterface $semesters,
        private EnrollmentServiceInterface $enrollmentService,
    ) {
    }

    public function available(User $user): array
    {
        $student = $this->studentOf($user);
        $semester = $this->semesters->current();
        $max = (int) config('school.max_credits_per_semester');

        if (! $semester?->registrationOpen()) {
            return ['semester' => null, 'max_credits' => $max, 'credits' => 0, 'courses' => []];
        }

        $history = $this->enrollments->forStudent($student->id);
        $mine = $history->filter(fn ($e) => $e->course->semester_id === $semester->id);

        $recorded = array_flip($this->attendances->recordedCourseIds($student->id));
        $courses = $this->courses->all(['semester_id' => $semester->id])
            ->sortBy('code')
            ->values()
            ->map(function (Course $course) use ($student, $history, $mine, $recorded) {
                $enrollment = $mine->first(fn ($e) => $e->course_id === $course->id);

                $registration = $this->enrollmentService->evaluate($student->id, $course, $history);
                if (! $enrollment && isset($recorded[$course->id])) {
                    $registration['eligible'] = false;
                    $registration['reasons'][] = 'Contact the school to review prior attendance.';
                }

                return $course->toArray() + [
                    'registration' => $registration,
                    'registered_credits' => $enrollment?->credits(),
                    'attendance_recorded' => isset($recorded[$course->id]),
                    'can_cancel' => $enrollment !== null && ! isset($recorded[$course->id])
                        && $enrollment->grade?->midterm === null
                        && $enrollment->grade?->final === null,
                ];
            });

        return [
            'semester' => $semester,
            'max_credits' => $max,
            'credits' => (int) $mine->sum(fn ($e) => $e->credits()),
            'courses' => $courses,
        ];
    }

    public function register(User $user, Course $course): void
    {
        $student = $this->studentOf($user);
        $this->enrollmentService->enroll($student->id, $course, currentOnly: true);
    }

    public function cancel(User $user, Course $course): void
    {
        $student = $this->studentOf($user);
        $this->enrollmentService->withdraw($student->id, $course, currentOnly: true);
    }

    private function studentOf(User $user): Student
    {
        return $this->students->findByUserId($user->id)
            ?? throw new NotFoundHttpException('Student profile not found.');
    }
}
