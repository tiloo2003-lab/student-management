<?php

namespace App\Services;

use App\Contracts\Repositories\EnrollmentRepositoryInterface;
use App\Contracts\Services\AcademicServiceInterface;
use App\Support\GradeCalculator;
use Illuminate\Support\Collection;

class AcademicService implements AcademicServiceInterface
{
    public function __construct(private EnrollmentRepositoryInterface $enrollments)
    {
    }

    public function transcript(int $studentId, array $filters = []): array
    {
        $all = $this->enrollments->forStudent($studentId)
            ->sortByDesc(fn ($e) => $e->course->semester->start_date);
        $items = $this->applyFilters($all, $filters);

        $semesters = $items
            ->groupBy(fn ($e) => $e->course->semester_id)
            ->map(function ($group) {
                $semester = $group->first()->course->semester;
                $summary = GradeCalculator::summarize($group);

                return [
                    'semester' => $semester->only(['id', 'name', 'academic_year', 'is_current']),
                    'registered_credits' => (int) $group->sum(fn ($e) => $e->credits()),
                    'graded_credits' => $summary['credits'],
                    'credits_earned' => $summary['credits_earned'],
                    'credits_failed' => $summary['credits_failed'],
                    'gpa' => $summary['gpa'],
                    'gpa4' => $summary['gpa4'],
                    'classification' => GradeCalculator::classification($summary['gpa']),
                    'courses' => $group->map(fn ($e) => [
                        'id' => $e->id,
                        'code' => $e->course->code,
                        'name' => $e->course->subject->name,
                        'credits' => $e->credits(),
                        'class_code' => $e->class_code_at_enrollment,
                        'midterm' => $e->grade?->midterm,
                        'final' => $e->grade?->final,
                        'total' => $e->grade?->total,
                        'letter' => $e->grade?->letter,
                        'under_review' => (bool) $e->under_review,
                        'passed' => $e->grade?->total !== null ? GradeCalculator::passed($e->grade->total) : null,
                    ])->values(),
                ];
            })
            ->values();

        $summary = GradeCalculator::summarize($items);

        return [
            'semesters' => $semesters,
            'cumulative' => [
                'gpa' => $summary['gpa'],
                'gpa4' => $summary['gpa4'],
                'graded_credits' => $summary['credits'],
                'credits_earned' => $summary['credits_earned'],
                'credits_failed' => $summary['credits_failed'],
                'classification' => GradeCalculator::classification($summary['gpa']),
            ],
            'standing' => $this->standing(empty($filters['subject_id'])
                ? $semesters->first(fn ($s) => $s['graded_credits'] > 0)
                : null),
            'options' => $this->options($all),
        ];
    }

    private function applyFilters(Collection $items, array $filters): Collection
    {
        return $items
            ->when(! empty($filters['academic_year']), fn ($c) => $c->filter(
                fn ($e) => $e->course->semester->academic_year === $filters['academic_year']
            ))
            ->when(! empty($filters['semester_id']), fn ($c) => $c->filter(
                fn ($e) => (int) $e->course->semester_id === (int) $filters['semester_id']
            ))
            ->when(! empty($filters['subject_id']), fn ($c) => $c->filter(
                fn ($e) => (int) $e->course->subject_id === (int) $filters['subject_id']
            ))
            ->values();
    }

    private function options(Collection $all): array
    {
        return [
            'academic_years' => $all->map(fn ($e) => $e->course->semester->academic_year)->unique()->sortDesc()->values(),
            'semesters' => $all->map(fn ($e) => $e->course->semester->only(['id', 'name', 'academic_year']))
                ->unique('id')->values(),
            'subjects' => $all->map(fn ($e) => ['id' => $e->course->subject->id, 'name' => $e->course->subject->name])
                ->unique('id')->sortBy('name')->values(),
        ];
    }

    private function standing(?array $last): array
    {
        if (! $last) {
            return ['warning' => null, 'scholarship' => null];
        }

        $name = $last['semester']['name'];
        $warningGpa = (float) config('school.warning_gpa');
        $minGpa = (float) config('school.scholarship_min_gpa');
        $minCredits = (int) config('school.scholarship_min_credits');

        $warning = $last['gpa'] < $warningGpa
            ? "Academic warning: the average score for {$name} is {$last['gpa']}, below the threshold of {$warningGpa}."
            : null;

        $eligible = $last['gpa'] >= $minGpa && $last['credits_failed'] === 0 && $last['graded_credits'] >= $minCredits;
        $scholarship = $eligible
            ? "Eligible for the study-encouragement scholarship ({$name}): average score {$last['gpa']}, no failed subjects."
            : null;

        return ['warning' => $warning, 'scholarship' => $scholarship];
    }
}
