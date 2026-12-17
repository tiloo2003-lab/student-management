<?php

namespace App\Support;

use Illuminate\Support\Carbon;

final class SchoolCalendar
{
    public static function today(): string
    {
        return now(config('school.timezone'))->toDateString();
    }

    public static function date(string $date): Carbon
    {
        return Carbon::parse($date, config('school.timezone'))->startOfDay();
    }

    public static function gradingClosed(string $end): bool
    {
        return self::today() > self::date($end)->addDays((int) config('school.grade_lock_days'))->toDateString();
    }
}
