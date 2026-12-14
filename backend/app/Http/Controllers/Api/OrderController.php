<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Food;
use App\Models\Order;
use App\Models\User;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class OrderController extends Controller
{
    use ApiResponse;

    private const MAX_TOTAL = 4_294_967_295;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $orders = $user->isSeller() ? $user->ordersAsSeller() : $user->ordersAsCustomer();

        return $this->success($orders->with('customer:id,name')->latest('id')->get()->map($this->orderData(...)));
    }

    public function store(Request $request): JsonResponse
    {
        $customer = $request->user();
        abort_unless($customer->role === User::ROLE_CUSTOMER, 403);

        $data = $request->validate([
            'food_id' => ['required', 'integer', 'min:1'],
            'quantity' => ['required', 'integer', 'min:1', 'max:2147483647'],
            'unit_price' => ['sometimes', 'required', 'integer', 'min:0', 'max:'.self::MAX_TOTAL],
        ]);
        $quantity = (int) $data['quantity'];

        $order = DB::transaction(function () use ($customer, $data, $quantity) {
            // A conditional write reserves stock before reading the row, including on SQLite.
            $available = Food::whereKey($data['food_id'])->where('is_active', true);
            $reserved = (clone $available)->where('stock', '>=', $quantity)->decrement('stock', $quantity);
            $food = $available->firstOrFail();

            if (! $reserved) {
                throw ValidationException::withMessages(['quantity' => 'Stok tidak mencukupi.']);
            }
            if (isset($data['unit_price']) && (int) $data['unit_price'] !== $food->discount_price) {
                throw ValidationException::withMessages(['unit_price' => 'Harga berubah. Buka ulang produk sebelum memesan.']);
            }
            if ($food->discount_price > intdiv(self::MAX_TOTAL, $quantity)) {
                throw ValidationException::withMessages(['quantity' => 'Total pesanan melebihi batas.']);
            }

            return $customer->ordersAsCustomer()->create([
                'code' => 'RF-'.strtoupper(bin2hex(random_bytes(8))),
                'seller_id' => $food->seller_id,
                'food_id' => $food->id,
                'food_name' => $food->name,
                'quantity' => $quantity,
                'total' => $food->discount_price * $quantity,
                'status' => Order::STATUS_PENDING,
            ])->setRelation('customer', $customer);
        }, 3);

        return $this->success($this->orderData($order), 'Pesanan berhasil dibuat.', 201);
    }

    public function updateStatus(Request $request, int $order): JsonResponse
    {
        $seller = $request->user();
        abort_unless($seller->isSeller(), 403);

        $previousStatuses = [
            Order::STATUS_CONFIRMED => [Order::STATUS_PENDING],
            Order::STATUS_PICKED_UP => [Order::STATUS_CONFIRMED],
            Order::STATUS_CANCELLED => [Order::STATUS_PENDING, Order::STATUS_CONFIRMED],
        ];
        $data = $request->validate(['status' => ['required', Rule::in(array_keys($previousStatuses))]]);
        $status = $data['status'];

        $updated = DB::transaction(function () use ($seller, $order, $status, $previousStatuses) {
            $ownedOrder = $seller->ordersAsSeller()->whereKey($order);
            $changed = (clone $ownedOrder)
                ->whereIn('status', $previousStatuses[$status])
                ->update(['status' => $status]);
            $current = $ownedOrder->with('customer:id,name')->firstOrFail();

            if ($current->status !== $status) {
                throw ValidationException::withMessages(['status' => 'Status pesanan tidak dapat diubah.']);
            }

            if ($changed && $status === Order::STATUS_CANCELLED && $current->food_id !== null) {
                Food::whereKey($current->food_id)->increment('stock', $current->quantity);
            }

            return $current;
        }, 3);

        return $this->success($this->orderData($updated), 'Status pesanan berhasil diperbarui.');
    }

    private function orderData(Order $order): array
    {
        return [
            'id' => $order->id,
            'food_id' => $order->food_id,
            'customer_id' => $order->customer_id,
            'seller_id' => $order->seller_id,
            'food_name' => $order->food_name,
            'customer_name' => $order->customer->name,
            'quantity' => $order->quantity,
            'total' => $order->total,
            'code' => $order->code,
            'status' => $order->status,
        ];
    }
}
