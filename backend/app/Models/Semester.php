<?php

namespace App\Models;

use App\Support\SchoolCalendar;
use Illuminate\Database\Eloquent\Model;

class Semester extends Model
{
    protected $fillable = ['name', 'academic_year', 'term', 'start_date', 'end_date', 'is_current'];

    protected $casts = [
        'start_date' => 'date:Y-m-d',
        'end_date' => 'date:Y-m-d',
        'is_current' => 'boolean',
    ];

    public function registrationOpen(): bool
    {
        $today = SchoolCalendar::today();

        return $this->is_current && $this->start_date->toDateString() <= $today && $today <= $this->end_date->toDateString();
    }
}
