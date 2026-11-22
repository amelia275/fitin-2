<?php

namespace App\Models;

use App\WishlistVerdict;
use Database\Factories\WishlistItemFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class WishlistItem extends Model
{
    /** @use HasFactory<WishlistItemFactory> */
    use HasFactory;

    protected $fillable = [
        'user_id',
        'name',
        'category_id',
        'brand',
        'price',
        'url',
        'photo_path',
        'color_hex',
        'color_name',
        'verdict',
        'reason_primary',
        'evidence',
        'pairing_count',
        'projected_cpw',
        'kept_anyway',
        'checked_at',
        'purchased_at',
        'item_id',
    ];

    protected $casts = [
        'price' => 'integer',
        'verdict' => WishlistVerdict::class,
        'evidence' => 'array',
        'pairing_count' => 'integer',
        'projected_cpw' => 'integer',
        'kept_anyway' => 'boolean',
        'checked_at' => 'datetime',
        'purchased_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function item(): BelongsTo
    {
        return $this->belongsTo(Item::class);
    }
}
