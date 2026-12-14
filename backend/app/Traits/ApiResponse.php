<?php

namespace App\Traits;

use Illuminate\Http\JsonResponse;

/**
 * Format respons JSON yang seragam untuk seluruh endpoint API:
 *   sukses : { "success": true,  "message": "...", "data": ... }
 *   gagal  : { "success": false, "message": "...", "errors": {...}? }
 */
trait ApiResponse
{
    protected function success(mixed $data = null, string $message = 'OK', int $status = 200): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => $message,
            'data'    => $data,
        ], $status);
    }

    protected function error(string $message, int $status = 400, mixed $errors = null): JsonResponse
    {
        $body = ['success' => false, 'message' => $message];

        if ($errors !== null) {
            $body['errors'] = $errors;
        }

        return response()->json($body, $status);
    }
}
