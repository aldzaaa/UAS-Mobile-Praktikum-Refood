<?php

return [
    'paths' => ['api/*', 'storage/foods/*'],
    'allowed_methods' => ['*'],
    'allowed_origins' => array_filter(array_map('trim', explode(',', (string) env('CORS_ALLOWED_ORIGINS', '')))),
    'allowed_origins_patterns' => env('APP_ENV', 'production') === 'local'
        ? ['#^http://(?:localhost|127\.0\.0\.1)(?::\d+)?$#']
        : [],
    'allowed_headers' => ['Accept', 'Authorization', 'Content-Type'],
    'exposed_headers' => [],
    'max_age' => 600,
    'supports_credentials' => false,
];
