<?php

namespace App\Services;

use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Contracts\Repositories\EnrollmentRepositoryInterface;
use App\Contracts\Repositories\StudentRepositoryInterface;
use App\Contracts\Services\AcademicServiceInterface;
use App\Contracts\Services\StudentPortalServiceInterface;
use App\Models\User;
use App\Support\AttendanceSummary;
use Illuminate\Support\Collection;

class StudentPortalService implements StudentPortalServiceInterface
{
    public function __construct(
        private EnrollmentRepositoryInterface $enrollments,
        private AttendanceRepositoryInterface $attendances,
        private StudentRepositoryInterface $students,
        private AcademicServiceInterface $academic,
    ) {
    }

    public function courses(User $user): Collection
    {
        return $this->enrollments->forStudent($this->studentIdOf($user))
            ->sortByDesc(fn ($e) => $e->course->semester->start_date)
            ->values();
    }

    public function grades(User $user, array $filters = []): array
    {
        $transcript = $this->academic->transcript($this->studentIdOf($user), $filters);
        $cumulative = $transcript['cumulative'];

        return [
            'gpa' => $cumulative['gpa'],
            'gpa4' => $cumulative['gpa4'],
            'credits' => $cumulative['graded_credits'],
            'credits_earned' => $cumulative['credits_earned'],
            'credits_failed' => $cumulative['credits_failed'],
            'classification' => $cumulative['classification'],
            'standing' => $transcript['standing'],
            'semesters' => $transcript['semesters'],
            'options' => $transcript['options'],
        ];
    }

    public function attendance(User $user): array
    {
        $studentId = $this->studentIdOf($user);
        $items = $this->attendances->forStudent($studentId);
        $courses = $this->enrollments->forStudent($studentId);
        $sessions = $this->attendances->sessionCounts($courses->pluck('course_id')->all());
        $byCourse = $items->groupBy('course_id');

        return [
            'sections' => $courses->sortByDesc(fn ($e) => $e->course->semester->start_date)
                ->map(function ($e) use ($sessions, $byCourse) {
                    $counts = $byCourse->get($e->course_id, collect())->countBy('status')->all();

                    return [
                        'code' => $e->course->code,
                        'subject' => $e->course->subject->name,
                        'semester' => $e->course->semester->name,
                    ] + AttendanceSummary::forStudent($sessions[$e->course_id][$e->student_id] ?? 0, $counts);
                })->values(),
            'summary' => [
                'total' => $items->count(),
                'present' => $items->where('status', 'present')->count(),
                'late' => $items->where('status', 'late')->count(),
                'absent' => $items->where('status', 'absent')->count(),
                'excused' => $items->where('status', 'excused')->count(),
            ],
            'items' => $items,
        ];
    }

    private function studentIdOf(User $user): int
    {
        return $this->students->findByUserId($user->id)->id;
    }
}
