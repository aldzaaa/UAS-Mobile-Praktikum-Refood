<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    public const ROLE_SELLER   = 'seller';
    public const ROLE_CUSTOMER = 'customer';
    public const ROLES         = [self::ROLE_SELLER, self::ROLE_CUSTOMER];

    protected $fillable = ['name', 'email', 'phone', 'role', 'password'];

    protected $hidden = ['password', 'remember_token'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password'          => 'hashed',
        ];
    }

    public function isSeller(): bool
    {
        return $this->role === self::ROLE_SELLER;
    }

    /** Produk yang dijual (khusus seller). */
    public function foods(): HasMany
    {
        return $this->hasMany(Food::class, 'seller_id');
    }

    /** Pesanan yang dibuat user ini sebagai pembeli. */
    public function ordersAsCustomer(): HasMany
    {
        return $this->hasMany(Order::class, 'customer_id');
    }

    /** Pesanan masuk untuk user ini sebagai penjual. */
    public function ordersAsSeller(): HasMany
    {
        return $this->hasMany(Order::class, 'seller_id');
    }
}
