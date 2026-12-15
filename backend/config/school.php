<?php

return [
    'timezone' => env('SCHOOL_TIMEZONE', 'Asia/Ho_Chi_Minh'),
    'max_credits_per_semester' => 24,
    'max_courses_per_teacher' => 6,
    'max_class_size' => 60,
    'max_homeroom_classes' => 2,

    'absence_ratio_limit' => 0.2,
    'min_sessions_for_ban' => 5,
    'grade_lock_days' => 14,
    'pass_mark' => 4.0,

    'warning_gpa' => 4.0,
    'scholarship_min_gpa' => 8.0,
    'scholarship_min_credits' => 15,

    'login_max_attempts' => 5,
    'login_lock_minutes' => 15,

    'comment_max_links' => 1,
    'comment_duplicate_seconds' => 60,
    'comment_banned_words' => ['casino', 'betting', 'viagra', 'xxx', 'spam'],
];
