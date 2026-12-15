<?php

namespace App\Contracts\Repositories;

use App\Models\Teacher;

interface TeacherRepositoryInterface extends BaseRepositoryInterface
{
    public function lockForAssignment(int $id): Teacher;

    public function findByUserId(int $userId): ?Teacher;
}
