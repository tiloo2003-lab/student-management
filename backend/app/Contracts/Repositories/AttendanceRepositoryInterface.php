<?php

namespace App\Contracts\Repositories;

use Illuminate\Database\Eloquent\Collection;

interface AttendanceRepositoryInterface extends BaseRepositoryInterface
{
    public function forCourseOnDate(int $courseId, string $date): Collection;

    public function record(int $courseId, int $studentId, string $date, string $status, ?string $note, int $version): void;

    public function absenceDates(int $courseId): array;

    public function recordedStudentIds(int $courseId): array;

    public function recordedCourseIds(int $studentId): array;

    public function forStudent(int $studentId): Collection;

    public function courseSummary(int $courseId): array;

    /** @return array<int, array<int, int>> Eligible session counts by course and student. */
    public function sessionCounts(array $courseIds): array;
}
