<?php

namespace App\Repositories;

use App\Contracts\Repositories\GradeRepositoryInterface;
use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Models\Grade;
use App\Support\AttendanceSummary;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Collection;

class GradeRepository extends BaseRepository implements GradeRepositoryInterface
{
    protected string $model = Grade::class;

    public function __construct(private AttendanceRepositoryInterface $attendance)
    {
    }

    public function upsert(int $enrollmentId, array $data): Grade
    {
        return Grade::updateOrCreate(['enrollment_id' => $enrollmentId], $data);
    }

    /** @return Collection<int, object{enrollment_id: int, course_id: int, code: string, absent: int}> */
    public function pendingReview(?array $courseIds = null): Collection
    {
        $rows = DB::table('attendances as a')
            ->join('enrollments as e', function ($join): void {
                $join->on('e.course_id', '=', 'a.course_id')->on('e.student_id', '=', 'a.student_id');
            })
            ->join('courses as c', 'c.id', '=', 'e.course_id')
            ->join('grades as g', 'g.enrollment_id', '=', 'e.id')
            ->when($courseIds !== null, fn ($q) => $q->whereIn('e.course_id', $courseIds))
            ->whereNotNull('g.final')->where('a.status', 'absent')
            ->whereRaw('(e.enrolled_at IS NULL OR DATE(e.enrolled_at) <= a.date)')
            ->selectRaw('e.id as enrollment_id, e.course_id, e.student_id, c.code, COUNT(*) as absent')
            ->groupBy('e.id', 'e.course_id', 'e.student_id', 'c.code')->get();
        $sessions = $this->attendance->sessionCounts($rows->pluck('course_id')->unique()->all());

        return $rows->filter(fn ($row) => AttendanceSummary::forStudent(
            $sessions[$row->course_id][$row->student_id] ?? 0, ['absent' => $row->absent]
        )['banned'])->keyBy('enrollment_id');
    }

    public function distribution(): Collection
    {
        return Grade::query()
            ->whereNotNull('letter')
            ->whereIntegerNotInRaw('enrollment_id', $this->pendingReview()->keys()->all())
            ->selectRaw('letter as label, COUNT(*) as total')
            ->groupBy('letter')
            ->orderBy('letter')
            ->toBase()
            ->get();
    }
}
