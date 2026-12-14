<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;

class CategoryController extends Controller
{
    use ApiResponse;

    /** GET /api/categories (publik) */
    public function index(): JsonResponse
    {
        return $this->success(
            Category::orderBy('id')->get(['id', 'name']),
            'Daftar kategori berhasil diambil.'
        );
    }
}
