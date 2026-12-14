<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class UserSeeder extends Seeder
{
    /**
     * Akun uji coba (password sama: 12345678).
     */
    public function run(): void
    {
        User::firstOrCreate(['email' => 'seller@refood.com'], [
            'name'     => 'Toko Roti Sinar',
            'phone'    => '081234567890',
            'role'     => User::ROLE_SELLER,
            'password' => '12345678', // di-hash otomatis oleh cast 'hashed' pada model User
        ]);

        User::firstOrCreate(['email' => 'seller2@refood.com'], [
            'name'     => 'Dapur Surplus Malang',
            'phone'    => '081234567891',
            'role'     => User::ROLE_SELLER,
            'password' => '12345678',
        ]);

        User::firstOrCreate(['email' => 'customer@refood.com'], [
            'name'     => 'Budi',
            'phone'    => '081298765432',
            'role'     => User::ROLE_CUSTOMER,
            'password' => '12345678',
        ]);
    }
}
