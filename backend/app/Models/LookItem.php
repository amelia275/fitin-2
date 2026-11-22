<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LookItem extends Model
{
    protected $fillable = ['look_id', 'item_id', 'role'];

    public function look(): BelongsTo
    {
        return $this->belongsTo(Look::class);
    }

    public function item(): BelongsTo
    {
        return $this->belongsTo(Item::class);
    }
}
