<?php

namespace App\Support;

use Illuminate\Support\Facades\DB;

final class SchoolDataChecks
{
    /** @return array{missing: int, registrations: int} */
    public static function attendanceGaps(): array
    {
        $dates = DB::table('attendances as a')
            ->join('enrollments as marked', function ($join): void {
                $join->on('marked.course_id', '=', 'a.course_id')->on('marked.student_id', '=', 'a.student_id');
            })->whereRaw('(marked.enrolled_at IS NULL OR DATE(marked.enrolled_at) <= a.date)')
            ->select(['a.course_id', 'a.date'])->distinct();

        $gaps = DB::table('enrollments as e')->joinSub($dates, 'd', 'd.course_id', '=', 'e.course_id')
            ->whereRaw('(e.enrolled_at IS NULL OR DATE(e.enrolled_at) <= d.date)')
            ->whereNotExists(fn ($q) => $q->from('attendances as m')
                ->whereColumn('m.course_id', 'e.course_id')->whereColumn('m.student_id', 'e.student_id')
                ->whereColumn('m.date', 'd.date'))
            ->selectRaw('COUNT(*) as missing, COUNT(DISTINCT e.id) as registrations')->first();

        return ['missing' => (int) $gaps->missing, 'registrations' => (int) $gaps->registrations];
    }

    /** @return list<string> */
    public static function issues(): array
    {
        $today = SchoolCalendar::today();
        $issues = [];
        $add = static function (int $count, string $description) use (&$issues): void {
            if ($count > 0) {
                $issues[] = $count.' '.$description;
            }
        };

        $students = DB::table('enrollments as a')->join('enrollments as b', 'a.student_id', '=', 'b.student_id')
            ->join('courses as x', 'x.id', '=', 'a.course_id')->join('courses as y', 'y.id', '=', 'b.course_id')
            ->whereColumn('x.id', '<', 'y.id')->whereColumn('x.semester_id', 'y.semester_id')
            ->whereColumn('x.day_of_week', 'y.day_of_week')->whereColumn('x.start_period', '<=', 'y.end_period')
            ->whereColumn('x.end_period', '>=', 'y.start_period')->count();
        $add($students, 'student timetable conflicts.');

        $sections = DB::table('courses as x')->join('courses as y', 'x.semester_id', '=', 'y.semester_id')
            ->whereColumn('x.id', '<', 'y.id')->whereColumn('x.day_of_week', 'y.day_of_week')
            ->whereColumn('x.start_period', '<=', 'y.end_period')->whereColumn('x.end_period', '>=', 'y.start_period');
        $add((clone $sections)->whereColumn('x.teacher_id', 'y.teacher_id')->count(), 'teacher timetable conflicts.');
        $add($sections->where('x.room', '!=', '')->whereColumn('x.room', 'y.room')->count(), 'room timetable conflicts.');

        $enrollments = DB::table('enrollments as e')->join('courses as c', 'c.id', '=', 'e.course_id')
            ->join('semesters as s', 's.id', '=', 'c.semester_id');
        $add((clone $enrollments)->whereNull('e.enrolled_at')->count(), 'registrations without an enrollment date.');
        $add((clone $enrollments)->whereRaw('DATE(e.enrolled_at) NOT BETWEEN s.start_date AND s.end_date')->count(),
            'registrations outside the semester.');
        $add((clone $enrollments)
            ->whereRaw('(e.class_id_at_enrollment IS NULL OR e.class_code_at_enrollment IS NULL OR e.credits_at_enrollment IS NULL)')
            ->whereRaw('(e.class_id_at_enrollment IS NOT NULL OR e.class_code_at_enrollment IS NOT NULL OR e.credits_at_enrollment IS NOT NULL)')
            ->count(), 'registrations with incomplete historical class or credit data.');

        $marks = DB::table('attendances as a')->join('courses as c', 'c.id', '=', 'a.course_id')
            ->join('semesters as s', 's.id', '=', 'c.semester_id');
        $add((clone $marks)->join('enrollments as e', function ($join): void {
            $join->on('a.student_id', '=', 'e.student_id')->on('a.course_id', '=', 'e.course_id');
        })->whereRaw('a.date < DATE(e.enrolled_at)')->count(), 'attendance marks before enrollment.');
        $add((clone $marks)->whereRaw('a.date NOT BETWEEN s.start_date AND s.end_date OR a.date > ?', [$today])->count(),
            'attendance marks outside the semester or in the future.');
        $weekday = DB::getDriverName() === 'sqlite'
            ? "((CAST(strftime('%w', a.date) AS integer) + 6) % 7) + 2"
            : 'WEEKDAY(a.date) + 2';
        $add($marks->whereRaw('c.day_of_week <> '.$weekday)->count(), 'attendance marks outside the scheduled weekday.');

        $add(DB::table('courses as c')->join('teachers as t', 'c.teacher_id', '=', 't.id')
            ->join('users as u', 't.user_id', '=', 'u.id')->join('semesters as s', 's.id', '=', 'c.semester_id')
            ->where('s.end_date', '>=', $today)->where('u.status', '!=', 'active')->count(),
            'current or upcoming sections assigned to inactive teachers.');
        $add(DB::table('classes as cl')->join('teachers as t', 'cl.homeroom_teacher_id', '=', 't.id')
            ->join('users as u', 'u.id', '=', 't.user_id')->where('u.status', '!=', 'active')->count(),
            'homeroom classes assigned to inactive teachers.');
        $add(DB::table('semesters')->where('is_current', true)->where('end_date', '<', $today)->count(),
            'expired semesters still marked current.');

        return $issues;
    }
}
