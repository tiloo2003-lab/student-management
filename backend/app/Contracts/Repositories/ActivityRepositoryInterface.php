<?php

namespace App\Contracts\Repositories;

use App\Models\Enrollment;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

interface ActivityRepositoryInterface
{
    public function record(User $actor, string $action, ?Enrollment $enrollment = null, ?array $changes = null, ?string $date = null): void;

    public function history(?int $courseId, ?string $filter): LengthAwarePaginator;
}
