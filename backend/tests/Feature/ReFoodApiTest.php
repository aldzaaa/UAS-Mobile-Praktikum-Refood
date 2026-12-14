<?php

namespace Tests\Feature;

use App\Models\Food;
use App\Models\User;
use Database\Seeders\DemoDataSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ReFoodApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        $this->seed(DemoDataSeeder::class);
    }

    public function test_registration_profile_and_token_revocation(): void
    {
        $email = 'pembeli-baru@example.com';
        $this->postJson('/api/register', [
            'name' => 'Pembeli Baru',
            'email' => $email,
            'phone' => '081234567890',
            'password' => 'sandi-demo-1',
            'role' => 'customer',
        ])->assertCreated();

        $token = $this->postJson('/api/login', ['email' => $email, 'password' => 'sandi-demo-1'])
            ->assertOk()->json('data.token');
        $this->withToken($token)->putJson('/api/user', [
            'name' => 'Pembeli Ubah',
            'phone' => '+6281234567890',
            'role' => 'seller',
        ])->assertOk()->assertJsonPath('data.user.name', 'Pembeli Ubah')->assertJsonPath('data.user.role', 'customer');

        $this->postJson('/api/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/user')->assertUnauthorized();
        $this->assertDatabaseHas('users', ['email' => $email, 'phone' => '+6281234567890']);
    }

    public function test_orders_reserve_stock_and_only_the_owner_can_change_status(): void
    {
        $food = Food::where('name', 'Croissant')->firstOrFail();
        $customer = User::where('email', 'customer@refood.com')->firstOrFail();
        Sanctum::actingAs($customer);

        $this->postJson('/api/orders', ['food_id' => $food->id, 'quantity' => 1, 'unit_price' => 1])
            ->assertUnprocessable()->assertJsonValidationErrors('unit_price');
        $this->assertSame($food->stock, $food->fresh()->stock);

        $order = $this->postJson('/api/orders', [
            'food_id' => $food->id,
            'quantity' => $food->stock,
            'unit_price' => $food->discount_price,
        ])->assertCreated()->assertJsonPath('data.total', $food->stock * $food->discount_price)->json('data');
        $this->assertSame(0, $food->fresh()->stock);
        $this->postJson('/api/orders', ['food_id' => $food->id, 'quantity' => 1])
            ->assertUnprocessable()->assertJsonValidationErrors('quantity');
        $this->getJson('/api/orders')->assertJsonPath('data.0.code', $order['code']);

        $url = '/api/orders/'.$order['id'].'/status';
        $this->patchJson($url, ['status' => 'cancelled'])->assertForbidden();
        Sanctum::actingAs(User::where('email', 'seller2@refood.com')->firstOrFail());
        $this->getJson('/api/orders')->assertJsonCount(0, 'data');
        $this->patchJson($url, ['status' => 'cancelled'])->assertNotFound();

        Sanctum::actingAs($food->seller);
        $this->patchJson($url, ['status' => 'picked_up'])->assertUnprocessable();
        $this->patchJson($url, ['status' => 'confirmed'])->assertOk();
        $this->patchJson($url, ['status' => 'cancelled'])->assertOk();
        $this->patchJson($url, ['status' => 'cancelled'])->assertOk();
        $this->assertSame($food->stock, $food->fresh()->stock);

        $this->deleteJson('/api/foods/'.$food->id)->assertOk();
        $this->getJson('/api/orders')->assertJsonPath('data.0.food_id', null)
            ->assertJsonPath('data.0.food_name', 'Croissant');
    }

    public function test_food_upload_edit_and_reseeding_preserve_existing_data(): void
    {
        $food = Food::where('name', 'Croissant')->firstOrFail();
        Sanctum::actingAs($food->seller);
        $payload = [
            'name' => 'Produk Uji', 'category' => 'Roti', 'normal_price' => 10000,
            'discount_price' => 5000, 'location' => 'Malang', 'stock' => 3,
            'pickup_start' => '16:00', 'pickup_end' => '20:00',
        ];
        $photo = database_path('seeders/food-images/croissant.jpg');
        $data = $this->post('/api/foods', $payload + [
            'image' => new UploadedFile($photo, 'croissant.jpg', 'image/jpeg', test: true),
        ], ['Accept' => 'application/json'])->assertCreated()->json('data');
        $this->get($data['image'])->assertOk()->assertHeader('Content-Type', 'image/jpeg');

        $uri = '/api/foods/'.$data['id'];
        $this->putJson($uri, $payload + ['expected_stock' => 4])->assertUnprocessable();
        unset($payload['stock']);
        $this->post($uri, $payload + [
            '_method' => 'PUT',
            'image' => new UploadedFile($photo, 'pengganti.jpg', 'image/jpeg', test: true),
        ], ['Accept' => 'application/json'])->assertOk()->assertJsonPath('data.stock', 3);
        $this->get($data['image'])->assertNotFound();

        $food->update(['stock' => 1]);
        $this->seed(DemoDataSeeder::class);
        $this->assertSame(1, $food->fresh()->stock);
        $this->assertSame(1, Food::where('name', 'Croissant')->count());
    }
}
