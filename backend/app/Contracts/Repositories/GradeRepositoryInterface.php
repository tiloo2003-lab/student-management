<?php

namespace App\Contracts\Repositories;

use App\Models\Grade;
use Illuminate\Support\Collection;

interface GradeRepositoryInterface extends BaseRepositoryInterface
{
    public function upsert(int $enrollmentId, array $data): Grade;

    public function pendingReview(?array $courseIds = null): Collection;

    public function distribution(): Collection;
}
