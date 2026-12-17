<?php

return [
    'path' => env('BACKUP_PATH', storage_path('app/private/backups')),
    'key' => env('BACKUP_KEY', env('APP_KEY')),
    'dump' => env('MYSQLDUMP_BINARY', 'mysqldump'),
    'client' => env('MYSQL_BINARY', 'mysql'),
    'daily' => env('BACKUP_DAILY', false),
];
