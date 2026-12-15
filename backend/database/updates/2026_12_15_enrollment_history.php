<?php

use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

foreach (['credits_at_enrollment', 'class_id_at_enrollment', 'class_code_at_enrollment'] as $column) {
    if (! Schema::hasColumn('enrollments', $column)) {
        Schema::table('enrollments', function (Blueprint $table) use ($column): void {
            match ($column) {
                'credits_at_enrollment' => $table->unsignedTinyInteger($column)->nullable(),
                'class_id_at_enrollment' => $table->unsignedBigInteger($column)->nullable()->index(),
                'class_code_at_enrollment' => $table->string($column, 20)->nullable(),
            };
        });
    }
}

/** Existing rows have no earlier baseline. Never refresh a captured value on subsequent upgrades. */
DB::table('enrollments')->where(function ($query): void {
    $query->whereNull('credits_at_enrollment')->orWhereNull('class_id_at_enrollment')->orWhereNull('class_code_at_enrollment');
})->update([
    'credits_at_enrollment' => DB::raw('COALESCE(credits_at_enrollment, (SELECT s.credits FROM courses c JOIN subjects s ON s.id=c.subject_id WHERE c.id=enrollments.course_id))'),
    'class_id_at_enrollment' => DB::raw('COALESCE(class_id_at_enrollment, (SELECT st.class_id FROM students st WHERE st.id=enrollments.student_id))'),
    'class_code_at_enrollment' => DB::raw('COALESCE(class_code_at_enrollment, (SELECT cl.code FROM students st JOIN classes cl ON cl.id=st.class_id WHERE st.id=enrollments.student_id))'),
    'updated_at' => DB::raw('updated_at'),
]);
