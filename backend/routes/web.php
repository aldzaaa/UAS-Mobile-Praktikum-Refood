<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

Route::get('/', fn () => response()->json(['name' => 'ReFood API']));

Route::get('/storage/foods/{file}', function (string $file) {
    $disk = Storage::disk('public');
    $path = 'foods/'.$file;
    abort_unless($disk->exists($path), 404);

    return $disk->response($path, headers: [
        'Cache-Control' => 'public, max-age=3600',
        'X-Content-Type-Options' => 'nosniff',
    ]);
})->where('file', '[A-Za-z0-9_-]+\.(?i:jpe?g|png|webp)');
