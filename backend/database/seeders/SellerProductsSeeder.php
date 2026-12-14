<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Food;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

class SellerProductsSeeder extends Seeder
{
    public function run(): void
    {
        $sellerEmails = [
            'seller@refood.com',
            'seller2@refood.com',
        ];
        $sellers = User::whereIn('email', $sellerEmails)->get()->keyBy('email');

        foreach ($sellerEmails as $email) {
            $seller = $sellers->get($email);
            if (! $seller) {
                throw new RuntimeException(
                    "Akun seller {$email} tidak ditemukan. Seeder ini tidak membuat akun."
                );
            }

            if (! $seller->isSeller()) {
                throw new RuntimeException("Akun {$email} bukan akun seller.");
            }
        }

        $categoryNames = ['Roti', 'Makanan Berat', 'Minuman', 'Camilan'];
        $categories = Category::whereIn('name', $categoryNames)->get()->keyBy('name');

        foreach ($categoryNames as $name) {
            if (! $categories->has($name)) {
                throw new RuntimeException(
                    "Kategori {$name} tidak ditemukan. Seeder ini tidak membuat kategori."
                );
            }
        }

        $products = [
            [
                'seller_email' => 'seller@refood.com',
                'name' => 'Roti Cokelat',
                'category' => 'Roti',
                'stock' => 5,
                'normal_price' => 8000,
                'discount_price' => 5000,
                'pickup_start' => '16:00',
                'pickup_end' => '20:00',
                'allergen' => 'Mengandung gluten, susu, dan cokelat.',
                'description' => 'Roti cokelat lembut dari kelebihan produksi hari ini, masih layak dikonsumsi.',
                'location' => 'Jl. Contoh No. 1, Malang',
                'emoji' => '🍞',
            ],
            [
                'seller_email' => 'seller@refood.com',
                'name' => 'Donat Gula',
                'category' => 'Camilan',
                'stock' => 8,
                'normal_price' => 6000,
                'discount_price' => 4000,
                'pickup_start' => '16:00',
                'pickup_end' => '20:00',
                'allergen' => 'Mengandung gluten, telur, dan susu.',
                'description' => 'Donat gula lembut dari kelebihan produksi hari ini.',
                'location' => 'Jl. Contoh No. 1, Malang',
                'emoji' => '🍩',
            ],
            [
                'seller_email' => 'seller@refood.com',
                'name' => 'Croissant',
                'category' => 'Roti',
                'stock' => 4,
                'normal_price' => 15000,
                'discount_price' => 10000,
                'pickup_start' => '16:00',
                'pickup_end' => '19:00',
                'allergen' => 'Mengandung gluten, susu, dan telur.',
                'description' => 'Croissant renyah yang merupakan stok berlebih hari ini.',
                'location' => 'Jl. Contoh No. 1, Malang',
                'emoji' => '🥐',
            ],
            [
                'seller_email' => 'seller@refood.com',
                'name' => 'Susu Cokelat Botol',
                'category' => 'Minuman',
                'stock' => 6,
                'normal_price' => 10000,
                'discount_price' => 7000,
                'pickup_start' => '16:00',
                'pickup_end' => '19:00',
                'allergen' => 'Mengandung susu. Simpan dalam lemari pendingin.',
                'description' => 'Susu cokelat kemasan yang masih dalam masa konsumsi dan disimpan dingin.',
                'location' => 'Jl. Contoh No. 1, Malang',
                'emoji' => '🥛',
            ],
            [
                'seller_email' => 'seller2@refood.com',
                'name' => 'Risoles Mayo',
                'category' => 'Camilan',
                'stock' => 10,
                'normal_price' => 5000,
                'discount_price' => 3500,
                'pickup_start' => '15:00',
                'pickup_end' => '18:00',
                'allergen' => 'Mengandung telur, susu, dan gluten.',
                'description' => 'Risoles mayo dari produksi berlebih hari ini, masih layak dikonsumsi.',
                'location' => 'Jl. Contoh No. 2, Malang',
                'emoji' => '🥟',
            ],
            [
                'seller_email' => 'seller2@refood.com',
                'name' => 'Pastel Sayur',
                'category' => 'Camilan',
                'stock' => 8,
                'normal_price' => 4000,
                'discount_price' => 3000,
                'pickup_start' => '15:00',
                'pickup_end' => '18:00',
                'allergen' => 'Mengandung gluten dan telur.',
                'description' => 'Pastel isi sayuran dari kelebihan produksi hari ini.',
                'location' => 'Jl. Contoh No. 2, Malang',
                'emoji' => '🥟',
            ],
            [
                'seller_email' => 'seller2@refood.com',
                'name' => 'Nasi Kuning Komplit',
                'category' => 'Makanan Berat',
                'stock' => 5,
                'normal_price' => 15000,
                'discount_price' => 10000,
                'pickup_start' => '11:00',
                'pickup_end' => '13:00',
                'allergen' => 'Dapat mengandung telur dan bahan alergen dari lauk.',
                'description' => 'Nasi kuning dengan lauk dari kelebihan pesanan hari ini.',
                'location' => 'Jl. Contoh No. 2, Malang',
                'emoji' => '🍛',
            ],
            [
                'seller_email' => 'seller2@refood.com',
                'name' => 'Es Teh Manis',
                'category' => 'Minuman',
                'stock' => 10,
                'normal_price' => 5000,
                'discount_price' => 3000,
                'pickup_start' => '15:00',
                'pickup_end' => '18:00',
                'allergen' => 'Tidak ada alergen yang diketahui.',
                'description' => 'Es teh manis kemasan yang dibuat hari ini.',
                'location' => 'Jl. Contoh No. 2, Malang',
                'emoji' => '🧋',
            ],
        ];

        $images = [
            'Roti Cokelat' => 'roti_cokelat.jpg',
            'Donat Gula' => 'donat_gula.jpg',
            'Croissant' => 'croissant.jpg',
            'Susu Cokelat Botol' => 'susu_cokelat.png',
            'Risoles Mayo' => 'risoles_mayo.jpg',
            'Pastel Sayur' => 'pastel_sayur.jpg',
            'Es Teh Manis' => 'es_teh_manis.jpg',
        ];
        foreach ($products as $product) {
            $seller = $sellers->get($product['seller_email']);
            $category = $categories->get($product['category']);
            unset($product['seller_email'], $product['category']);

            $food = Food::firstOrNew([
                'seller_id' => $seller->id,
                'name' => $product['name'],
            ]);
            if ($food->exists) {
                continue;
            }

            $food->fill($product + ['category_id' => $category->id, 'is_active' => true]);
            $filename = $images[$food->name] ?? null;
            if ($filename !== null) {
                $path = 'foods/demo-'.$filename;
                $contents = file_get_contents(__DIR__.'/food-images/'.$filename);
                if ($contents === false || ! Storage::disk('public')->put($path, $contents)) {
                    throw new RuntimeException("Gagal menyiapkan foto demo {$filename}.");
                }
                $food->image = $path;
            }

            $food->save();
        }
    }
}
