<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Food;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;
use RuntimeException;
use Throwable;

class FoodController extends Controller
{
    use ApiResponse;

    /** GET /api/foods (publik) */
    public function index(Request $request): JsonResponse
    {
        $filters = $request->validate([
            'q' => ['nullable', 'string', 'max:255'],
            'category' => ['nullable', 'string', 'max:50'],
        ]);

        $foods = Food::query()
            ->with(['seller:id,name', 'category:id,name'])
            ->where('is_active', true)
            ->when(isset($filters['q']), fn ($query) => $query->where('name', 'like', '%'.$filters['q'].'%'))
            ->when(isset($filters['category']), fn ($query) => $query->whereHas('category', fn ($category) => $category
                ->where('name', $filters['category'])))
            ->latest('id')
            ->get();

        return $this->success($foods->map(fn (Food $food) => $this->foodData($food))->values());
    }

    /** POST /api/foods (seller) */
    public function store(Request $request): JsonResponse
    {
        $this->ensureSeller($request);
        $data = $this->validatedFood($request);
        $category = Category::where('name', $data['category'])->firstOrFail();
        unset($data['category']);

        $image = $this->storeImage($request);
        $data['image'] = $image;
        $data['emoji'] ??= '🍽️';

        try {
            $food = $request->user()->foods()->create($data + ['category_id' => $category->id]);
        } catch (Throwable $e) {
            if ($image !== null) {
                Storage::disk('public')->delete($image);
            }
            throw $e;
        }

        return $this->success(
            $this->foodData($food->load(['seller:id,name', 'category:id,name'])),
            'Produk berhasil ditambahkan.',
            201
        );
    }

    /** PUT /api/foods/{food} (seller pemilik) */
    public function update(Request $request, int $food): JsonResponse
    {
        $this->ensureSeller($request);
        $product = $request->user()->foods()->findOrFail($food);
        $data = $this->validatedFood($request, updating: true);
        $category = Category::where('name', $data['category'])->firstOrFail();
        $expectedStock = $data['expected_stock'] ?? null;
        unset($data['category'], $data['expected_stock'], $data['image']);
        $data['category_id'] = $category->id;
        if (array_key_exists('emoji', $data)) {
            $data['emoji'] ??= '🍽️';
        }

        $oldImage = $product->image;
        $image = $this->storeImage($request);
        $update = $request->user()->foods()->whereKey($food);
        if ($expectedStock !== null) {
            $update->where('stock', $expectedStock);
        }
        if ($image !== null) {
            $data['image'] = $image;
            $update->where('image', $oldImage);
        }

        try {
            $changed = $update->update($data);
            if (! $changed) {
                $product = $request->user()->foods()->findOrFail($food);
                if (($expectedStock !== null && $product->stock !== (int) $expectedStock) || $image !== null) {
                    throw ValidationException::withMessages(['stock' => 'Produk telah berubah. Buka ulang formulir.']);
                }
            }
        } catch (Throwable $e) {
            if ($image !== null) {
                Storage::disk('public')->delete($image);
            }
            throw $e;
        }

        if ($image !== null && $oldImage) {
            Storage::disk('public')->delete($oldImage);
        }

        return $this->success(
            $this->foodData($product->refresh()->load(['seller:id,name', 'category:id,name'])),
            'Produk berhasil diperbarui.'
        );
    }

    /** DELETE /api/foods/{food} (seller pemilik) */
    public function destroy(Request $request, int $food): JsonResponse
    {
        $this->ensureSeller($request);
        $product = $request->user()->foods()->findOrFail($food);
        $image = $product->image;
        $product->delete();

        if ($image) {
            Storage::disk('public')->delete($image);
        }

        return $this->success(null, 'Produk berhasil dihapus.');
    }

    private function ensureSeller(Request $request): void
    {
        abort_unless($request->user()->isSeller(), 403);
    }

    private function storeImage(Request $request): ?string
    {
        if (! $request->hasFile('image')) {
            return null;
        }

        $path = $request->file('image')->store('foods', 'public');
        if ($path === false) {
            throw new RuntimeException('Gagal menyimpan foto produk.');
        }

        return $path;
    }

    private function validatedFood(Request $request, bool $updating = false): array
    {
        return $request->validate([
            'name'          => ['required', 'string', 'max:255'],
            'description'   => ['nullable', 'string', 'max:5000'],
            'category'      => ['required', 'string', 'exists:categories,name'],
            'normal_price'  => ['required', 'integer', 'min:1', 'max:2147483647'],
            'discount_price' => ['required', 'integer', 'min:0', 'lt:normal_price'],
            'stock'         => [...($updating ? ['sometimes'] : []), 'required', 'integer', 'min:0', 'max:2147483647'],
            'expected_stock' => ['sometimes', 'required', 'integer', 'min:0'],
            'location'      => ['required', 'string', 'max:255'],
            'pickup_start'  => ['required', 'string', 'max:10'],
            'pickup_end'    => ['required', 'string', 'max:10'],
            'allergen'      => ['nullable', 'string', 'max:255'],
            'emoji'         => ['nullable', 'string', 'max:16'],
            'image'         => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ]);
    }

    private function foodData(Food $food): array
    {
        return [
            'id'             => $food->id,
            'seller_id'      => $food->seller_id,
            'seller_name'    => $food->seller->name,
            'name'           => $food->name,
            'description'    => $food->description ?? '',
            'category'       => $food->category->name,
            'normal_price'   => $food->normal_price,
            'discount_price' => $food->discount_price,
            'stock'          => $food->stock,
            'location'       => $food->location,
            'pickup_start'   => $food->pickup_start,
            'pickup_end'     => $food->pickup_end,
            'allergen'       => $food->allergen ?? '',
            'emoji'          => $food->emoji,
            'image'          => $food->image ? '/storage/'.$food->image : null,
        ];
    }
}
