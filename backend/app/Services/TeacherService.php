<?php

namespace App\Services;

use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Contracts\Repositories\SchoolClassRepositoryInterface;
use App\Contracts\Repositories\TeacherRepositoryInterface;
use App\Contracts\Repositories\UserRepositoryInterface;
use App\Contracts\Services\TeacherServiceInterface;
use App\Contracts\Support\TransactionInterface;
use App\Support\SchoolCalendar;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\QueryException;
use Illuminate\Support\Arr;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class TeacherService extends CrudService implements TeacherServiceInterface
{
    private const PROFILE_FIELDS = ['department_id', 'teacher_code', 'degree', 'specialization', 'hired_date'];

    public function __construct(
        private TeacherRepositoryInterface $teachers,
        private UserRepositoryInterface $users,
        private CourseRepositoryInterface $courses,
        private SchoolClassRepositoryInterface $classes,
        private TransactionInterface $transaction,
    ) {
        parent::__construct($teachers);
    }

    public function create(array $data): Model
    {
        return $this->transaction->run(function () use ($data) {
            $user = $this->users->create([
                'name' => $data['name'],
                'email' => $data['email'],
                'phone' => $data['phone'] ?? null,
                'password' => $data['password'],
                'role' => 'teacher',
                'status' => $data['status'] ?? 'active',
            ]);

            return $this->teachers->create(Arr::only($data, self::PROFILE_FIELDS) + ['user_id' => $user->id]);
        });
    }

    public function update(int|string $id, array $data): Model
    {
        $this->transaction->run(function () use ($id, $data): void {
            $teacher = $this->teachers->lockForAssignment((int) $id);
            if (($data['status'] ?? null) === 'inactive' && $teacher->user->status === 'active') {
                $this->assertHasNoActiveOrUpcomingCourses($teacher->id);
                if ($this->classes->countByHomeroomTeacher($teacher->id) > 0) {
                    throw new UnprocessableEntityHttpException('Reassign homeroom classes before locking this teacher account.');
                }
            }

            $account = ['name' => $data['name'], 'email' => $data['email'], 'phone' => $data['phone'] ?? null];
            if (! empty($data['password'])) {
                $account['password'] = $data['password'];
            }
            if (! empty($data['status'])) {
                $account['status'] = $data['status'];
            }

            $this->users->update($teacher->user, $account);
            if (isset($account['password']) || ($account['status'] ?? null) === 'inactive') {
                $this->users->revokeTokens($teacher->user);
            }
            $this->teachers->update($teacher, Arr::only($data, self::PROFILE_FIELDS));
        });

        return $this->teachers->findOrFail($id);
    }

    public function delete(int|string $id): void
    {
        $teacher = $this->teachers->findOrFail($id);

        try {
            $this->transaction->run(fn () => $this->users->delete($teacher->user));
        } catch (QueryException) {
            throw new ConflictHttpException('This teacher is assigned to courses or classes and cannot be deleted.');
        }
    }

    private function assertHasNoActiveOrUpcomingCourses(int $teacherId): void
    {
        if ($this->courses->hasTeachingSince($teacherId, SchoolCalendar::today())) {
            throw new UnprocessableEntityHttpException('Reassign current and upcoming sections before locking this teacher account.');
        }
    }
}
