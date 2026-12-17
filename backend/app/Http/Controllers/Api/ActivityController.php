<?php

namespace App\Http\Controllers\Api;

use App\Contracts\Repositories\ActivityRepositoryInterface;
use App\Contracts\Repositories\GradeRepositoryInterface;
use App\Http\Controllers\Controller;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\Request;

class ActivityController extends Controller
{
    public function pending(GradeRepositoryInterface $grades): array
    {
        return $grades->pendingReview()->groupBy('course_id')->sortKeys()->map(fn ($rows) => [
            'id' => $rows->first()->course_id,
            'code' => $rows->first()->code,
            'count' => $rows->count(),
        ])->values()->all();
    }

    public function __invoke(Request $request, ActivityRepositoryInterface $activity): LengthAwarePaginator
    {
        $filters = $request->validate(['action' => ['nullable', 'in:Grades,Attendance,Exam ban review,Registration,Schedule']]);

        return $activity->history(null, $filters['action'] ?? null);
    }
}
