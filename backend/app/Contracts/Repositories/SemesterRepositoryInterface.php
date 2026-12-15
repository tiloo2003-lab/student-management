<?php

namespace App\Contracts\Repositories;

use App\Models\Semester;
use Illuminate\Database\Eloquent\Collection;

interface SemesterRepositoryInterface extends BaseRepositoryInterface
{
    public function lockForUpdate(int $id): Semester;

    public function recordsOutside(int $id, string $start, string $end): bool;

    public function current(): ?Semester;

    public function clearCurrentExcept(int $id): void;

    public function overlapping(string $start, string $end, ?int $exceptId = null): Collection;
}
