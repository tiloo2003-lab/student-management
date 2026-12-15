<?php

namespace App\Services;

use App\Contracts\Repositories\AttendanceRepositoryInterface;
use App\Contracts\Repositories\CourseRepositoryInterface;
use App\Contracts\Repositories\EnrollmentRepositoryInterface;
use App\Contracts\Repositories\GradeRepositoryInterface;
use App\Contracts\Repositories\TeacherRepositoryInterface;
use App\Contracts\Services\CourseServiceInterface;
use App\Contracts\Services\EnrollmentServiceInterface;
use App\Contracts\Support\TransactionInterface;
use App\Models\Course;
use App\Models\Enrollment;
use App\Support\Schedule;
use App\Support\SchoolCalendar;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\HttpKernel\Exception\UnprocessableEntityHttpException;

class CourseService extends CrudService implements CourseServiceInterface
{
    public function __construct(
        private TeacherRepositoryInterface $teachers,
        private AttendanceRepositoryInterface $attendances,
        private CourseRepositoryInterface $courses,
        private GradeRepositoryInterface $grades,
        private EnrollmentRepositoryInterface $enrollments,
        private EnrollmentServiceInterface $enrollmentService,
        private TransactionInterface $transaction,
    ) {
        parent::__construct($courses);
    }

    public function find(int|string $id): Model
    {
        $course = $this->courses->findOrFail($id);
        $course->setAttribute('registration_closed', $course->semester->end_date->toDateString() < SchoolCalendar::today());

        return $course;
    }

    public function create(array $data): Model
    {
        return $this->transaction->run(function () use ($data): Model {
            $this->assertActiveTeacher((int) $data['teacher_id']);
            $this->assertScheduleAvailable($data);

            return parent::create($data);
        });
    }

    public function update(int|string $id, array $data): Model
    {
        return $this->transaction->run(function () use ($id, $data): Model {
            $this->assertActiveTeacher((int) $data['teacher_id']);
            $course = $this->courses->lockForEnrollment((int) $id);
            $this->assertRosterAllowsUpdate($course, $data);
            $this->assertScheduleAvailable($data, $course->id);

            return $this->courses->update($course, $data);
        });
    }

    private function assertActiveTeacher(int $teacherId): void
    {
        if ($this->teachers->lockForAssignment($teacherId)->user?->status !== 'active') {
            throw new UnprocessableEntityHttpException('Select a teacher with an active account.');
        }
    }

    private function assertRosterAllowsUpdate(Course $course, array $data): void
    {
        $enrolled = $this->enrollments->countForCourse($course->id);

        if ($enrolled > 0) {
            if (! Schedule::isComplete($data)) {
                throw new UnprocessableEntityHttpException('A section with registered students must have a complete schedule.');
            }
            if ((int) $data['subject_id'] !== (int) $course->subject_id || (int) $data['semester_id'] !== (int) $course->semester_id) {
                throw new UnprocessableEntityHttpException('This course section already has enrolled students, so its subject or semester cannot be changed.');
            }
            if ((int) $data['max_students'] < $enrolled) {
                throw new UnprocessableEntityHttpException("Maximum capacity cannot be lower than the number of enrolled students ({$enrolled}).");
            }
            $rescheduled = (int) $data['day_of_week'] !== (int) $course->day_of_week
                || (int) $data['start_period'] !== (int) $course->start_period
                || (int) $data['end_period'] !== (int) $course->end_period;
            if ((int) $data['day_of_week'] !== (int) $course->day_of_week && $this->attendances->recordedStudentIds($course->id)) {
                throw new UnprocessableEntityHttpException('The weekday cannot change after attendance has been recorded.');
            }
            if ($rescheduled) {
                $conflict = $this->courses->otherSectionsSharingStudents($course)
                    ->first(fn ($section) => Schedule::conflicts($section, $data));
                if ($conflict) {
                    throw new UnprocessableEntityHttpException("An enrolled student has a schedule conflict with section {$conflict->code}.");
                }
            }
        }
    }

    public function delete(int|string $id): void
    {
        $this->transaction->run(function () use ($id) {
            $course = $this->courses->lockForEnrollment((int) $id);
            if ($this->enrollments->countGradedForCourse($course->id) > 0) {
                throw new ConflictHttpException('This course section has grades and cannot be deleted.');
            }

            if ($this->attendances->recordedStudentIds($course->id)) {
                throw new ConflictHttpException('This section has attendance records and cannot be deleted.');
            }

            parent::delete($id);
        });
    }

    public function students(Course $course): Collection
    {
        $recorded = array_flip($this->attendances->recordedStudentIds($course->id));

        $pending = $this->grades->pendingReview([$course->id]);

        return $this->enrollments->forCourse($course->id)->each(function (Enrollment $enrollment) use ($recorded, $pending): void {
            $enrollment->setAttribute('under_review', $pending->has($enrollment->id));
            $enrollment->setAttribute('attendance_recorded', isset($recorded[$enrollment->student_id]));
        });
    }

    public function addStudent(Course $course, int $studentId): void
    {
        $this->enrollmentService->enroll($studentId, $course);
    }

    public function removeStudent(Course $course, Enrollment $enrollment): void
    {
        if ($enrollment->course_id !== $course->id) {
            throw new NotFoundHttpException();
        }

        $this->enrollmentService->withdraw($enrollment->student_id, $course, currentOnly: false, enrollmentId: $enrollment->id);
    }

    private function assertScheduleAvailable(array $data, ?int $exceptId = null): void
    {
        $teacherCourses = $this->courses->forTeacherInSemester((int) $data['teacher_id'], (int) $data['semester_id'], $exceptId);

        $limit = (int) config('school.max_courses_per_teacher');
        if ($teacherCourses->count() >= $limit) {
            throw new UnprocessableEntityHttpException("The teacher is already assigned the maximum of {$limit} course sections this semester.");
        }

        $teacherConflict = $teacherCourses->first(fn ($c) => Schedule::conflicts($c, $data));
        if ($teacherConflict) {
            throw new UnprocessableEntityHttpException("The teacher has a schedule conflict with section {$teacherConflict->code}.");
        }

        if (! empty($data['room'])) {
            $roomConflict = $this->courses
                ->forRoomInSemester($data['room'], (int) $data['semester_id'], $exceptId)
                ->first(fn ($c) => Schedule::conflicts($c, $data));

            if ($roomConflict) {
                throw new UnprocessableEntityHttpException("Room {$data['room']} is already used by section {$roomConflict->code} at this time.");
            }
        }
    }
}
