<?php

namespace App\Models;

use Database\Factories\WearFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Wear extends Model
{
    /** @use HasFactory<WearFactory> */
    use HasFactory;

    protected $fillable = [
        'user_id',
        'item_id',
        'look_id',
        'worn_on',
        'note',
        'client_event_id',
    ];

    protected $casts = [
        'worn_on' => 'date',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function item(): BelongsTo
    {
        return $this->belongsTo(Item::class);
    }
}
