<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Food;
use App\Models\User;
use Illuminate\Database\Seeder;

class FoodSeeder extends Seeder
{
    public function run(): void
    {
        $seller = User::where('email', 'seller@refood.com')->firstOrFail();
        $categories = Category::pluck('id', 'name');

        $items = [
            // [nama, kategori, harga normal, harga diskon, stok, emoji, alergen]
            ['Roti Cokelat',      'Roti',          15000, 7000,  10, '🍞', 'Gluten, susu'],
            ['Roti Sobek Keju',   'Roti',          18000, 9000,  8,  '🥖', 'Gluten, susu, telur'],
            ['Nasi Ayam Geprek',  'Makanan Berat', 25000, 12000, 5,  '🍛', 'Tidak ada'],
            ['Nasi Goreng Spesial','Makanan Berat',22000, 11000, 6,  '🍚', 'Telur'],
            ['Es Teh Lemon',      'Minuman',       12000, 6000,  8,  '🍹', 'Tidak ada'],
            ['Kopi Susu Gula Aren','Minuman',      18000, 9000,  7,  '☕', 'Susu'],
            ['Donat Mix',         'Camilan',       20000, 10000, 6,  '🍩', 'Gluten, telur'],
            ['Risoles Ayam',      'Camilan',       15000, 7500,  12, '🥟', 'Gluten, telur'],
        ];

        foreach ($items as [$name, $category, $normal, $discount, $stock, $emoji, $allergen]) {
            Food::firstOrCreate(
                ['seller_id' => $seller->id, 'name' => $name],
                [
                    'category_id'    => $categories[$category],
                    'description'    => "$name tersedia sebagai makanan surplus. Masih layak dikonsumsi sesuai informasi dari penjual.",
                    'normal_price'   => $normal,
                    'discount_price' => $discount,
                    'stock'          => $stock,
                    'location'       => 'Jl. Contoh No. 1, Malang',
                    'pickup_start'   => '16.00',
                    'pickup_end'     => '20.00',
                    'allergen'       => $allergen,
                    'emoji'          => $emoji,
                    'is_active'      => true,
                ]
            );
        }
    }
}
