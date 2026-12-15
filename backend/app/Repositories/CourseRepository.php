<?php

namespace App\Repositories;

use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Models\Course;
use Illuminate\Database\Eloquent\Collection;

class CourseRepository extends BaseRepository implements CourseRepositoryInterface
{
    protected string $model = Course::class;

    protected array $with = ['subject:id,code,name,credits', 'teacher.user:id,name,status', 'semester:id,name,is_current,start_date,end_date'];

    protected array $withCount = ['enrollments'];

    protected array $searchable = ['code', 'subject.name'];

    protected array $filterable = ['semester_id', 'teacher_id', 'subject_id'];

    protected array $relationFilters = [
        'academic_year' => 'semester.academic_year',
        'department_id' => 'subject.department_id',
    ];

    public function forPortal(?int $teacherId = null, ?int $semesterId = null): Collection
    {
        return Course::with(['subject:id,code,name,credits', 'semester:id,name,is_current,start_date,end_date'])
            ->withCount('enrollments')
            ->when($teacherId, fn ($q) => $q->where('teacher_id', $teacherId))
            ->when($semesterId, fn ($q) => $q->where('semester_id', $semesterId))
            ->orderByDesc('semester_id')
            ->orderBy('code')
            ->get();
    }

    public function loadDetails(Course $course): Course
    {
        return $course->load(['subject:id,code,name,credits', 'semester:id,name,is_current,start_date,end_date', 'teacher']);
    }

    public function lockForEnrollment(int $id): Course
    {
        return Course::query()->lockForUpdate()->findOrFail($id)
            ->load([
                'semester' => fn ($query) => $query->sharedLock(),
                'subject:id,name,credits',
                'teacher.user:id,name,status',
            ]);
    }

    public function lockStudentSections(int $studentId): void
    {
        Course::query()->whereHas('enrollments', fn ($query) => $query->where('student_id', $studentId))
            ->orderBy('id')->lockForUpdate()->get(['id']);
    }

    public function otherSectionsSharingStudents(Course $course): Collection
    {
        $students = $course->enrollments()->select('student_id');

        return Course::query()
            ->where('semester_id', $course->semester_id)
            ->where('id', '!=', $course->id)
            ->whereHas('enrollments', fn ($query) => $query->whereIn('student_id', $students))
            ->get(['id', 'code', 'day_of_week', 'start_period', 'end_period']);
    }

    public function forTeacherInSemester(int $teacherId, int $semesterId, ?int $exceptId = null): Collection
    {
        return Course::with('subject:id,code,name,credits')
            ->where('teacher_id', $teacherId)
            ->where('semester_id', $semesterId)
            ->when($exceptId, fn ($q) => $q->where('id', '!=', $exceptId))
            ->get();
    }

    public function hasTeachingSince(int $teacherId, string $date): bool
    {
        return Course::query()->where('teacher_id', $teacherId)
            ->whereHas('semester', fn ($query) => $query->where('end_date', '>=', $date))->exists();
    }

    public function forRoomInSemester(string $room, int $semesterId, ?int $exceptId = null): Collection
    {
        return Course::with('subject:id,code,name,credits')
            ->where('room', $room)
            ->where('semester_id', $semesterId)
            ->when($exceptId, fn ($q) => $q->where('id', '!=', $exceptId))
            ->get();
    }

    public function countInSemester(int $semesterId): int
    {
        return Course::where('semester_id', $semesterId)->count();
    }
}
