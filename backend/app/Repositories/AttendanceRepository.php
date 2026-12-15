<?php

namespace App\Repositories;

use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Models\Attendance;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

class AttendanceRepository extends BaseRepository implements AttendanceRepositoryInterface
{
    protected string $model = Attendance::class;

    public function forCourseOnDate(int $courseId, string $date): Collection
    {
        return Attendance::where('course_id', $courseId)->whereDate('date', $date)->get();
    }

    public function record(int $courseId, int $studentId, string $date, string $status, ?string $note, int $version): void
    {
        Attendance::updateOrCreate(
            ['course_id' => $courseId, 'student_id' => $studentId, 'date' => $date],
            ['status' => $status, 'note' => $note, 'version' => $version]
        );
    }

    public function absenceDates(int $courseId): array
    {
        return $this->enrolledRecords()->where('course_id', $courseId)->where('status', 'absent')
            ->orderByDesc('date')->toBase()->get(['student_id', 'date'])
            ->groupBy('student_id')->map(fn ($rows) => $rows->pluck('date')->all())->all();
    }

    public function recordedStudentIds(int $courseId): array
    {
        return Attendance::where('course_id', $courseId)->distinct()->pluck('student_id')->all();
    }

    public function recordedCourseIds(int $studentId): array
    {
        return Attendance::where('student_id', $studentId)->distinct()->pluck('course_id')->all();
    }

    private function enrolledRecords(): Builder
    {
        return Attendance::query()->whereExists(fn ($query) => $query->selectRaw('1')->from('enrollments')
            ->whereColumn('enrollments.course_id', 'attendances.course_id')
            ->whereColumn('enrollments.student_id', 'attendances.student_id')
            ->whereRaw('(enrollments.enrolled_at IS NULL OR DATE(enrollments.enrolled_at) <= attendances.date)'));
    }

    public function forStudent(int $studentId): Collection
    {
        return $this->enrolledRecords()->with('course.subject:id,name')
            ->where('student_id', $studentId)
            ->orderByDesc('date')
            ->get();
    }

    public function sessionCounts(array $courseIds): array
    {
        if (! $courseIds) {
            return [];
        }
        $dates = $this->enrolledRecords()->whereIn('course_id', $courseIds)
            ->select(['course_id', 'date'])->distinct();
        $rows = DB::table('enrollments as e')
            ->joinSub($dates, 'sessions', 'sessions.course_id', '=', 'e.course_id')
            ->whereRaw('(e.enrolled_at IS NULL OR DATE(e.enrolled_at) <= sessions.date)')
            ->selectRaw('e.course_id, e.student_id, COUNT(*) as sessions')
            ->groupBy('e.course_id', 'e.student_id')->get();

        $counts = [];
        foreach ($rows as $row) {
            $counts[$row->course_id][$row->student_id] = (int) $row->sessions;
        }

        return $counts;
    }

    public function courseSummary(int $courseId): array
    {
        $rows = $this->enrolledRecords()
            ->where('course_id', $courseId)
            ->selectRaw('student_id, status, COUNT(*) as total')
            ->groupBy('student_id', 'status')
            ->toBase()
            ->get();

        $students = [];
        foreach ($rows as $row) {
            $students[$row->student_id][$row->status] = (int) $row->total;
        }

        return [
            'sessions' => $this->sessionCounts([$courseId])[$courseId] ?? [],
            'students' => $students,
        ];
    }
}
