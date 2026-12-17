<?php

use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

foreach (['grades', 'attendances'] as $name) {
    if (! Schema::hasColumn($name, 'version')) {
        Schema::table($name, function (Blueprint $table): void {
            $table->unsignedInteger('version')->default(0);
        });
    }
}

if (! Schema::hasTable('activity_log')) {
    Schema::create('activity_log', function (Blueprint $table): void {
        $table->id();
        $table->unsignedBigInteger('actor_id')->nullable();
        $table->string('actor', 120);
        $table->string('action', 120);
        $table->unsignedBigInteger('course_id')->nullable();
        $table->unsignedBigInteger('enrollment_id')->nullable();
        $table->string('student_code', 50)->nullable();
        $table->date('session_date')->nullable();
        $table->json('changes')->nullable();
        $table->timestamp('created_at')->useCurrent();
        $table->index(['course_id', 'id']);
        $table->index(['action', 'id']);
    });
}

if (! Schema::hasTable('password_reset_tokens')) {
    Schema::create('password_reset_tokens', function (Blueprint $table): void {
        $table->string('email', 150)->primary();
        $table->string('token');
        $table->timestamp('created_at')->nullable();
    });
}
