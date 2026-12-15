<?php

namespace App\Repositories;

use App\Contracts\Repositories\ActivityRepositoryInterface;
use App\Models\Enrollment;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

class ActivityRepository implements ActivityRepositoryInterface
{
    public function record(User $actor, string $action, ?Enrollment $enrollment = null, ?array $changes = null, ?string $date = null): void
    {
        DB::table('activity_log')->insert([
            'actor_id' => $actor->id,
            'actor' => $actor->name,
            'action' => $action,
            'course_id' => $enrollment?->course_id,
            'enrollment_id' => $enrollment?->id,
            'student_code' => $enrollment?->student->student_code,
            'session_date' => $date,
            'changes' => $changes === null ? null : json_encode($changes, JSON_THROW_ON_ERROR),
            'created_at' => now('UTC'),
        ]);
    }

    public function history(?int $courseId, ?string $filter): LengthAwarePaginator
    {
        return DB::table('activity_log as log')
            ->leftJoin('courses', 'courses.id', '=', 'log.course_id')
            ->select('log.*', 'courses.code as course_code')
            ->when($courseId, fn ($q) => $q->where('log.course_id', $courseId))
            ->when($filter, fn ($q) => $q->where('log.action', $filter))
            ->orderByDesc('log.id')->paginate(20)
            ->through(function (object $row): object {
                $row->changes = $row->changes ? json_decode($row->changes, true, flags: JSON_THROW_ON_ERROR) : null;
                $row->created_at = str_replace(' ', 'T', $row->created_at).'Z';

                return $row;
            });
    }
}
