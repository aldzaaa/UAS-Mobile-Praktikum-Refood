<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    use ApiResponse;

    /** POST /api/register */
    public function register(RegisterRequest $request): JsonResponse
    {
        $user = User::create($request->validated());

        return $this->success(
            $this->authPayload($user),
            'Registrasi berhasil.',
            201
        );
    }

    /** POST /api/login */
    public function login(LoginRequest $request): JsonResponse
    {
        $user = User::where('email', $request->validated('email'))->first();

        if (! $user || ! Hash::check($request->validated('password'), $user->password)) {
            return $this->error('Email atau password salah.', 401);
        }

        return $this->success($this->authPayload($user), 'Login berhasil.');
    }

    /** POST /api/logout  (butuh token) — hanya mencabut token yang sedang dipakai. */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return $this->success(null, 'Logout berhasil.');
    }

    /** GET /api/user  (butuh token) */
    public function user(Request $request): JsonResponse
    {
        return $this->success(
            ['user' => (new UserResource($request->user()))->resolve()],
            'Data user berhasil diambil.'
        );
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'phone' => ['required', 'string', 'regex:/^\+?[0-9]{9,15}$/'],
        ], [
            'name.required' => 'Nama wajib diisi.',
            'phone.regex' => 'Nomor telepon harus 9-15 digit angka.',
        ]);

        $user = $request->user();
        $user->update($data);

        return $this->success(['user' => (new UserResource($user))->resolve()], 'Profil berhasil diperbarui.');
    }

    private function authPayload(User $user): array
    {
        return [
            'user'       => (new UserResource($user))->resolve(),
            'token'      => $user->createToken('mobile')->plainTextToken,
            'token_type' => 'Bearer',
        ];
    }
}
