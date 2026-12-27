<?php

return [
    'paths' => ['api/dashkits', 'api/dashkits/auth/*'],
    'allowed_methods' => ['GET', 'PUT', 'POST', 'OPTIONS'],
    'allowed_origins' => array_merge([
        'https://dashkitmobile.netlify.app',
        'https://localhost',
        'capacitor://localhost',
    ], env('APP_ENV') === 'local' ? [
        'http://localhost:5173',
        'http://127.0.0.1:5173',
    ] : []),
    'allowed_origins_patterns' => [],
    'allowed_headers' => ['Authorization', 'Content-Type', 'Accept'],
    'exposed_headers' => [],
    'max_age' => 600,
    'supports_credentials' => false,
];
