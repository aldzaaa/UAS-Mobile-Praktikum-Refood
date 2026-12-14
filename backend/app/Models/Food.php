<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Food extends Model
{
    // Nama tabel eksplisit karena "food" adalah kata uncountable (plural-nya tidak otomatis "foods").
    protected $table = 'foods';

    protected $fillable = [
        'seller_id', 'category_id', 'name', 'description',
        'normal_price', 'discount_price', 'stock',
        'location', 'pickup_start', 'pickup_end',
        'allergen', 'emoji', 'image', 'is_active',
    ];

    protected function casts(): array
    {
        return [
            'normal_price'   => 'integer',
            'discount_price' => 'integer',
            'stock'          => 'integer',
            'is_active'      => 'boolean',
        ];
    }

    public function seller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'seller_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }
}
