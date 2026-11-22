<?php

namespace App\Models;

use App\ItemSource;
use App\ItemStatus;
use Database\Factories\ItemFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Item extends Model
{
    /** @use HasFactory<ItemFactory> */
    use HasFactory;

    use SoftDeletes;

    protected $fillable = [
        'user_id',
        'category_id',
        'name',
        'brand',
        'price',
        'color_hex',
        'color_name',
        'color_family',
        'descriptor',
        'status',
        'wears_since_wash',
        'last_worn_at',
        'photo_path',
        'photo_thumb_path',
        'source',
        'added_at',
        'wishlist_item_id',
    ];

    protected $casts = [
        'price' => 'integer',
        'status' => ItemStatus::class,
        'source' => ItemSource::class,
        'wears_since_wash' => 'integer',
        'last_worn_at' => 'datetime',
        'added_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function photos(): HasMany
    {
        return $this->hasMany(ItemPhoto::class);
    }

    public function wears(): HasMany
    {
        return $this->hasMany(Wear::class);
    }
}
