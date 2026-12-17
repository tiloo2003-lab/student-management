<?php

use Illuminate\Database\Schema\Blueprint;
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
