<?php

namespace App\Support;

class AttendanceSummary
{
    /** @param array<string, int> $counts */
    public static function forStudent(int $sessions, array $counts): array
    {
        $absent = $counts['absent'] ?? 0;
        $recorded = array_sum($counts);
        $ratio = $sessions > 0 ? $absent / $sessions : 0.0;

        return [
            'sessions' => $sessions,
            'recorded' => $recorded,
            'missing' => max(0, $sessions - $recorded),
            'absent' => $absent,
            'late' => $counts['late'] ?? 0,
            'excused' => $counts['excused'] ?? 0,
            'ratio' => round($ratio, 2),
            'banned' => $sessions >= (int) config('school.min_sessions_for_ban')
                && $ratio > (float) config('school.absence_ratio_limit'),
        ];
    }
}
