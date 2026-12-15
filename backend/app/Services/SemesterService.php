<?php

namespace App\Services;

use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Contracts\Repositories\SemesterRepositoryInterface;
use App\Contracts\Services\SemesterServiceInterface;
use App\Contracts\Support\TransactionInterface;
use App\Support\SchoolCalendar;
use Illuminate\Database\Eloquent\Model;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class SemesterService extends CrudService implements SemesterServiceInterface
{
    public function __construct(
        private TransactionInterface $transaction,
        private SemesterRepositoryInterface $semesters,
        private CourseRepositoryInterface $courses,
    ) {
        parent::__construct($semesters);
    }

    public function create(array $data): Model
    {
        return $this->transaction->run(function () use ($data): Model {
            $this->assertNoOverlap($data);

            return $this->syncCurrent(parent::create($data));
        });
    }

    public function update(int|string $id, array $data): Model
    {
        return $this->transaction->run(function () use ($id, $data): Model {
            $semester = $this->semesters->lockForUpdate((int) $id);
            $this->assertNoOverlap($data, (int) $id);
            $end = $semester->end_date->toDateString();
            if ($data['start_date'] !== $semester->start_date->toDateString() || $data['end_date'] !== $end) {
                if ($this->semesters->recordsOutside((int) $id, $data['start_date'], $data['end_date'])) {
                    throw new UnprocessableEntityHttpException('The new dates exclude existing registrations or attendance.');
                }
                if (SchoolCalendar::gradingClosed($end) && ! SchoolCalendar::gradingClosed($data['end_date'])
                    && $this->courses->countInSemester((int) $id) > 0) {
                    throw new UnprocessableEntityHttpException('Editing semester dates cannot reopen locked grading.');
                }
            }

            return $this->syncCurrent($this->semesters->update($semester, $data));
        });
    }

    public function delete(int|string $id): void
    {
        $semester = $this->semesters->findOrFail($id);

        if ($semester->is_current) {
            throw new ConflictHttpException('The current semester cannot be deleted.');
        }
        if ($this->courses->countInSemester($semester->id) > 0) {
            throw new ConflictHttpException('This semester has course sections and cannot be deleted.');
        }

        parent::delete($id);
    }

    private function assertNoOverlap(array $data, ?int $exceptId = null): void
    {
        $overlap = $this->semesters->overlapping($data['start_date'], $data['end_date'], $exceptId)->first();

        if ($overlap) {
            throw new UnprocessableEntityHttpException("The semester dates overlap with \"{$overlap->name}\".");
        }
    }

    private function syncCurrent(Model $semester): Model
    {
        if ($semester->is_current) {
            $this->semesters->clearCurrentExcept($semester->id);
        }

        return $semester;
    }
}
