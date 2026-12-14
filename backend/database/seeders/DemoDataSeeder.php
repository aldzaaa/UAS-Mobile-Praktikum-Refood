<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        if (! app()->environment('local', 'testing')) {
            throw new \RuntimeException('Data demo hanya tersedia di lingkungan lokal dan tes.');
        }

        $this->call([
            DatabaseSeeder::class,
            UserSeeder::class,
            SellerProductsSeeder::class,
            FoodSeeder::class,
        ]);
    }
}
