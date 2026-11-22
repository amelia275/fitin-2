<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Look extends Model
{
    protected $fillable = [
        'look_set_id',
        'position',
        'title',
        'context',
        'match_score',
        'reasons',
    ];

    protected $casts = [
        'position' => 'integer',
        'match_score' => 'integer',
        'reasons' => 'array',
    ];

    public function set(): BelongsTo
    {
        return $this->belongsTo(LookSet::class, 'look_set_id');
    }

    public function items(): BelongsToMany
    {
        return $this->belongsToMany(Item::class, 'look_items')
            ->withPivot('role')
            ->withTimestamps();
    }
}
