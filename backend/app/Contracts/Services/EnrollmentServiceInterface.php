<?php

namespace App\Contracts\Services;

use App\Models\Course;
use App\Models\Enrollment;
use Illuminate\Support\Collection;

interface EnrollmentServiceInterface
{
    public function evaluate(int $studentId, Course $course, ?Collection $history = null): array;

    public function enroll(int $studentId, Course $course, bool $currentOnly = false): Enrollment;

    public function withdraw(int $studentId, Course $course, bool $currentOnly, ?int $enrollmentId = null): void;
}
