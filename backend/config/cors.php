<?php

return [
    'paths' => ['api/*', 'sanctum/csrf-cookie'],
    'allowed_methods' => ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    'allowed_origins' => match (env('APP_ENV')) {
        'local', 'testing' => [env('FRONTEND_URL', 'http://127.0.0.1:5173'), 'http://localhost:5173', 'http://127.0.0.1:5173'],
        'staging' => ['https://student-management-kohl-zeta.vercel.app'],
        default => [rtrim((string) env('FRONTEND_URL', env('APP_URL')), '/')],
    },
    'allowed_origins_patterns' => [],
    'allowed_headers' => ['*'],
    'exposed_headers' => ['Content-Disposition'],
    'max_age' => 600,
    'supports_credentials' => false,
];
