<?php

namespace App\Support;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;
use RuntimeException;
use Symfony\Component\Process\Process;
use ZipArchive;

class PortalBackup
{
    private string $directory;

    private string $key;

    public function __construct()
    {
        $this->directory = rtrim((string) config('backup.path'), '/\\');
        $this->key = (string) config('backup.key');
        if (strlen($this->key) < 32 || $this->directory === '') {
            throw new RuntimeException('Configure a private BACKUP_PATH and a BACKUP_KEY or APP_KEY of at least 32 characters.');
        }
        File::ensureDirectoryExists($this->directory, 0700);
        if (str_starts_with(realpath($this->directory).DIRECTORY_SEPARATOR, realpath(public_path()).DIRECTORY_SEPARATOR)) {
            throw new RuntimeException('Use a backup directory outside public/.');
        }
    }

    private function client(string $tool, array $arguments): Process
    {
        $connection = DB::connection();
        $config = $connection->getConfig();
        if (! in_array($config['driver'], ['mysql', 'mariadb'], true)) {
            throw new RuntimeException('Portal backups require MySQL or MariaDB.');
        }

        $options = ['--no-defaults', '--default-character-set=utf8mb4', '--user='.$config['username']];
        if (! empty($config['unix_socket'])) {
            $options[] = '--socket='.$config['unix_socket'];
        } else {
            $options[] = '--protocol=tcp';
            $options[] = '--host='.$config['host'];
            $options[] = '--port='.$config['port'];
        }
        if (! empty($config['options'][\Pdo\Mysql::ATTR_SSL_CA])) {
            $options[] = '--ssl-ca='.$config['options'][\Pdo\Mysql::ATTR_SSL_CA];
        }

        return new Process([config('backup.'.$tool), ...$options, ...$arguments], base_path(), [
            'MYSQL_PWD' => (string) $config['password'],
        ], timeout: 1800);
    }

    private function add(ZipArchive $archive, string $path, string $name): void
    {
        if (! $archive->addFile($path, $name)
            || ! $archive->setEncryptionName($name, ZipArchive::EM_AES_256, $this->key)) {
            throw new RuntimeException('Could not encrypt backup entry.');
        }
    }

    public function create(): string
    {
        $database = DB::connection()->getDatabaseName();
        if (! preg_match('/^[a-zA-Z0-9_]+$/D', $database)) {
            throw new RuntimeException('Expected a simple MySQL database name.');
        }
        $name = 'portal-'.now('UTC')->format('Ymd-His').'-'.Str::random(8).'.zip';
        $path = $this->directory.DIRECTORY_SEPARATOR.$name;
        $sql = $path.'.sql';
        $sessions = $path.'.sessions.sql';
        $archive = new ZipArchive();
        try {
            $temporary = array_values(array_filter(['personal_access_tokens', 'password_reset_tokens'], fn (string $table) => Schema::hasTable($table)));
            $options = ['--single-transaction', '--quick', '--no-tablespaces', '--skip-add-drop-table', '--hex-blob'];
            $ignore = array_map(fn (string $table) => '--ignore-table='.$database.'.'.$table, $temporary);
            $this->client('dump', [...$options, ...$ignore, '--result-file='.$sql, $database])->mustRun();
            if ($temporary) {
                $this->client('dump', [...$options, '--no-data', '--result-file='.$sessions, $database, ...$temporary])->mustRun();
            }
            if (! is_file($sql) || ! filesize($sql) || $archive->open($path, ZipArchive::CREATE | ZipArchive::EXCL) !== true) {
                throw new RuntimeException('Could not prepare the backup.');
            }
            $this->add($archive, $sql, 'database.sql');
            if ($temporary) {
                $this->add($archive, $sessions, 'sessions.sql');
            }
            if (is_dir(public_path('uploads'))) {
                foreach (File::allFiles(public_path('uploads')) as $file) {
                    if (! $file->isLink()) {
                        $this->add($archive, $file->getPathname(), 'uploads/'.str_replace('\\', '/', $file->getRelativePathname()));
                    }
                }
            }
            if (! $archive->close()) {
                throw new RuntimeException('Could not finalize backup.');
            }
            File::put($path.'.hmac', hash_hmac_file('sha256', $path, $this->key));
            $this->verify($name);

            return $path;
        } finally {
            unset($archive);
            File::delete([$sql, $sessions]);
        }
    }

    private function open(string $name): ZipArchive
    {
        if (! preg_match('/^portal-\d{8}-\d{6}-[a-zA-Z0-9]{8}\.zip$/D', $name)) {
            throw new RuntimeException('Provide the archive filename from BACKUP_PATH.');
        }
        $path = $this->directory.DIRECTORY_SEPARATOR.$name;
        if (! is_file($path) || ! is_file($path.'.hmac')
            || ! hash_equals(trim(File::get($path.'.hmac')), hash_hmac_file('sha256', $path, $this->key))) {
            throw new RuntimeException('Backup is missing or its signature is invalid.');
        }
        $archive = new ZipArchive();
        if ($archive->open($path, ZipArchive::RDONLY) !== true || ! $archive->setPassword($this->key)
            || $archive->locateName('database.sql') === false) {
            throw new RuntimeException('Could not open the database backup.');
        }

        return $archive;
    }

    public function verify(string $name): int
    {
        $archive = $this->open($name);
        $count = $archive->numFiles;
        for ($i = 0; $i < $count; $i++) {
            $stat = $archive->statIndex($i);
            $entry = $stat['name'];
            if (! preg_match('#^(database\.sql|sessions\.sql|uploads/(?!.*(?:^|/)\.\./)[^:\\\\]+)$#D', $entry)
                || str_contains($entry, '..') || $stat['encryption_method'] !== ZipArchive::EM_AES_256) {
                throw new RuntimeException('Invalid backup entry.');
            }
            $input = $archive->getStream($entry);
            $hash = hash_init('crc32b');
            if (! $input || hash_update_stream($hash, $input) !== $stat['size']
                || hash_final($hash) !== sprintf('%08x', $stat['crc'])) {
                throw new RuntimeException('Could not verify backup contents.');
            }
            fclose($input);
        }
        $archive->close();

        return $count;
    }

    public function restore(string $name, string $target): string
    {
        if (! preg_match('/^portal_restore_[a-z0-9_]{1,45}$/D', $target) || $target === DB::connection()->getDatabaseName()) {
            throw new RuntimeException('Use a new database name starting with portal_restore_.');
        }
        $this->verify($name);
        $archive = $this->open($name);
        $destination = $this->directory.DIRECTORY_SEPARATOR.$target;
        if (file_exists($destination)) {
            throw new RuntimeException('This restore directory already exists.');
        }
        // CREATE without IF NOT EXISTS deliberately fails when the destination is in use.
        $this->client('client', ['--execute=CREATE DATABASE '.$target.' CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci'])->mustRun();
        File::ensureDirectoryExists($destination, 0700);
        for ($i = 0; $i < $archive->numFiles; $i++) {
            $entry = $archive->getNameIndex($i);
            $input = $archive->getStream($entry);
            try {
                if (str_starts_with($entry, 'uploads/')) {
                    $file = $destination.DIRECTORY_SEPARATOR.$entry;
                    File::ensureDirectoryExists(dirname($file), 0700);
                    if (file_put_contents($file, $input) !== $archive->statIndex($i)['size']) {
                        throw new RuntimeException('Failed to restore uploaded files.');
                    }
                } else {
                    $this->client('client', ['--binary-mode', $target])->setInput($input)->mustRun();
                }
            } finally {
                fclose($input);
            }
        }
        $archive->close();

        return $destination;
    }
}
