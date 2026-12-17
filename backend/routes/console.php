<?php

use App\Contracts\Repositories\ActivityRepositoryInterface;
use App\Contracts\Repositories\GradeRepositoryInterface;
use App\Contracts\Repositories\UserRepositoryInterface;
use App\Support\PortalBackup;
use App\Support\SchoolDataChecks;
use Illuminate\Support\Facades\DB;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Schedule;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rules\Password;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('demo:populate {--preview : Validate all additions then roll back}', function () {
    if (app()->isProduction()) {
        $this->error('Demo data is disabled in production.');

        return 1;
    }
    \Illuminate\Support\Facades\DB::beginTransaction();
    try {
        $items = app(\App\Services\DemoExperienceService::class)->populate();
        if ($this->option('preview')) \Illuminate\Support\Facades\DB::rollBack();
        else \Illuminate\Support\Facades\DB::commit();
        foreach ($items as $item) $this->line($item);
        $this->info($this->option('preview') ? 'Preview passed. No rows saved.' : 'Demo data added. Existing data and passwords preserved.');
    } catch (\Throwable $e) {
        \Illuminate\Support\Facades\DB::rollBack();
        $this->error($e->getMessage());
        return 1;
    }
})->purpose('Add recruiter demo scenarios without resetting existing data');

Artisan::command('portal:first-admin', function (
    UserRepositoryInterface $users,
    ActivityRepositoryInterface $activity,
): int {
    if (DB::table('users')->where('role', 'admin')->exists()) {
        $this->error('An administrator already exists.');

        return 1;
    }

    $input = [
        'name' => trim((string) $this->ask('Administrator name')),
        'email' => strtolower(trim((string) $this->ask('School email'))),
        'password' => $this->secret('Password', false),
        'password_confirmation' => $this->secret('Confirm password', false),
    ];
    $validator = Validator::make($input, [
        'name' => ['required', 'string', 'max:120'],
        'email' => ['required', 'email', 'max:150', 'doesnt_end_with:@school.test', 'unique:users,email'],
        'password' => ['required', 'string', Password::min(12)->letters()->numbers(), 'confirmed'],
    ]);
    if ($validator->fails()) {
        $this->error($validator->errors()->first());

        return 1;
    }

    return DB::transaction(function () use ($users, $activity, $validator): int {
        if (DB::table('users')->where('role', 'admin')->lockForUpdate()->first()) {
            $this->error('An administrator already exists.');

            return 1;
        }
        $admin = $users->create($validator->validated() + ['role' => 'admin', 'status' => 'active']);
        $activity->record($admin, 'First administrator created');
        $this->info('Administrator created.');

        return 0;
    });
})->purpose('Set up the first administrator on a fresh installation without demo data');

Artisan::command('portal:check {--production : Also validate production settings}', function (
    GradeRepositoryInterface $grades,
): int {
    $errors = [];
    if ($this->option('production')) {
        foreach (['app.url', 'app.frontend_url'] as $key) {
            $url = (string) config($key);
            if (! filter_var($url, FILTER_VALIDATE_URL) || parse_url($url, PHP_URL_SCHEME) !== 'https'
                || in_array(parse_url($url, PHP_URL_HOST), ['localhost', '127.0.0.1', '[::1]', 'portal.example.org'], true)) {
                $errors[] = "Configure a public HTTPS address for {$key}.";
            }
        }
        if (! app()->isProduction() || config('app.debug') || config('demo.enabled') || config('demo.allow_reset')) {
            $errors[] = 'Use APP_ENV=production with debug and demo features disabled.';
        }
        if (in_array(config('mail.default'), ['log', 'array'], true) || config('mail.mailers.smtp.host') === 'smtp.example.org') {
            $errors[] = 'Set up an email delivery service for password resets.';
        }
        if (! config('backup.daily') || ! extension_loaded('zip') || strlen((string) config('backup.key')) < 32) {
            $errors[] = 'Configure daily backups with PHP Zip and a persistent key.';
        }
        if (! DB::table('users')->where('role', 'admin')->where('status', 'active')->where('email', 'not like', '%@school.test')->exists()) {
            $errors[] = 'An active school administrator is required. On a fresh installation run php artisan portal:first-admin.';
        }
        if (DB::table('users')->where('email', 'like', '%@school.test')->exists()) {
            $errors[] = 'Sample accounts remain in the production database.';
        }
    }
    if (! Schema::hasTable('activity_log') || ! Schema::hasTable('password_reset_tokens')
        || ! Schema::hasColumn('grades', 'version') || ! Schema::hasColumn('attendances', 'version')
        || ! Schema::hasColumns('enrollments', ['credits_at_enrollment', 'class_id_at_enrollment', 'class_code_at_enrollment'])) {
        $errors[] = 'Run php artisan portal:upgrade before deploying.';
    } else {
        $errors = array_merge($errors, SchoolDataChecks::issues());
        $legacy = DB::table('enrollments')
            ->whereNull('class_id_at_enrollment')->whereNull('class_code_at_enrollment')->whereNull('credits_at_enrollment')->count();
        if ($legacy > 0) {
            $this->warn("{$legacy} registrations have no historical class or credit data. Reports use current values for these rows.");
        }
        $gaps = SchoolDataChecks::attendanceGaps();
        if ($gaps['missing'] > 0) {
            $this->warn("Unmarked attendance entries = {$gaps['missing']}. Affected registrations = {$gaps['registrations']}. Unmarked entries do not count as absences.");
        }
    }

    $detached = DB::table('attendances as a')->whereNotExists(fn ($q) => $q->from('enrollments as e')
        ->whereColumn('a.student_id', 'e.student_id')->whereColumn('a.course_id', 'e.course_id'))->count();
    if ($detached) {
        $errors[] = "{$detached} attendance records have no matching enrollment. Review the source records.";
    }
    $pending = $grades->pendingReview();
    if ($pending->isNotEmpty()) {
        $errors[] = $pending->count().' results under review for exam bans. See Admin > Activity log.';
    }
    foreach ($errors as $error) {
        $this->error($error);
    }
    if (! $errors) {
        $this->info('Portal checks passed.');
    }

    return $errors ? 1 : 0;
})->purpose('Report deployment issues and inconsistent historical records without changing data');

Artisan::command('portal:backup', function (PortalBackup $backup): void {
    $path = $backup->create();
    $this->info("Encrypted backup verified: {$path}");
    $this->line('Retain the .zip and .hmac files together. Store the backup key separately.');
})->purpose('Export MySQL data and uploads, excluding login and password reset tokens');

Artisan::command('portal:verify {archive}', function (PortalBackup $backup, string $archive): void {
    $count = $backup->verify($archive);
    $this->info("Verified {$count} encrypted entries.");
})->purpose('Verify the backup signature and read every encrypted entry');

Artisan::command('portal:restore {archive} {target}', function (PortalBackup $backup, string $archive, string $target): void {
    $directory = $backup->restore($archive, $target);
    $this->info("Restored to new database {$target}. Files staged in {$directory}.");
    $this->line('Check the restored database and uploads before switching the application. The live database has not been replaced.');
})->purpose('Recover a signed backup to a new portal_restore_* database and a separate uploads directory');

if (config('backup.daily')) {
    Schedule::command('portal:backup')->dailyAt('02:00')->withoutOverlapping(120);
}
Schedule::command('auth:clear-resets')->hourly();

Artisan::command('portal:upgrade', function () {
    require database_path('updates/2026_11_17_post_likes.php');
    require database_path('updates/2026_12_14_portal.php');
    require database_path('updates/2026_12_15_enrollment_history.php');
    $this->info('Portal tables and version columns are ready. Existing data was preserved.');
})->purpose('Apply the additive portal update without running unrelated migrations');

Artisan::command('demo:reset', function () {
    $db = \Illuminate\Support\Facades\DB::connection();
    if (app()->isProduction() || ! config('demo.allow_reset') || ! str_ends_with($db->getDatabaseName(), '_demo')) {
        $this->error('Reset requires DEMO_ALLOW_RESET=true and a dedicated database ending in _demo.');
        return 1;
    }
    if (! $this->confirm('Replace all sample data in '.$db->getDatabaseName().'?', false)) return 1;
    $sql = file_get_contents(base_path('../database/seed.sql'));
    $sql = preg_replace('/^USE\s+student_management\s*;/mi', '', $sql);
    try {
        $db->statement('SET FOREIGN_KEY_CHECKS = 0');
        if (\Illuminate\Support\Facades\Schema::hasTable('post_likes')) $db->table('post_likes')->truncate();
        foreach (['activity_log', 'password_reset_tokens'] as $table) {
            if (Schema::hasTable($table)) {
                $db->table($table)->truncate();
            }
        }
        $db->unprepared($sql);
    } finally {
        $db->statement('SET FOREIGN_KEY_CHECKS = 1');
    }
    $this->info('Demo sample data restored.');
})->purpose('Restore sample data only in an explicitly configured demo database');
