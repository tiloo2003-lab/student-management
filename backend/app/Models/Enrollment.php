<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Enrollment extends Model
{
    protected $fillable = ['student_id', 'course_id', 'enrolled_at', 'credits_at_enrollment', 'class_id_at_enrollment', 'class_code_at_enrollment'];

    protected $casts = ['enrolled_at' => 'date:Y-m-d'];

    public function credits(): int
    {
        return (int) ($this->credits_at_enrollment ?? $this->course->subject->credits);
    }

    public function effectiveOn(string $date): bool
    {
        return $this->enrolled_at === null || $this->enrolled_at->toDateString() <= $date;
    }

    public function student()
    {
        return $this->belongsTo(Student::class);
    }

    public function course()
    {
        return $this->belongsTo(Course::class);
    }

    public function grade()
    {
        return $this->hasOne(Grade::class);
    }
}
