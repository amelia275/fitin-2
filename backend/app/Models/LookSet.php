<?php

namespace App\Models;

use App\LookSetStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LookSet extends Model
{
    protected $fillable = [
        'user_id',
        'brief',
        'mood',
        'note',
        'weather_temp',
        'weather_desc',
        'status',
        'engine',
        'generated_at',
    ];

    protected $casts = [
        'status' => LookSetStatus::class,
        'weather_temp' => 'decimal:1',
        'generated_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function looks(): HasMany
    {
        return $this->hasMany(Look::class);
    }
}
