<?php

namespace App\Jobs;

use App\Models\Item;
use App\Models\WishlistItem;
use App\Services\WishlistChecker;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class ComputeWishlistVerdict implements ShouldQueue
{
    use Queueable;

    public function __construct(public readonly int $wishlistItemId) {}

    public function handle(WishlistChecker $checker): void
    {
        $save = WishlistItem::find($this->wishlistItemId);
        if ($save === null) {
            return;
        }

        $result = $checker->check(
            [
                'name' => $save->name,
                'price' => $save->price,
                'color_name' => $save->color_name,
            ],
            Item::where('user_id', $save->user_id)->get(),
        );

        $save->update([
            'verdict' => $result['verdict'],
            'reason_primary' => $result['reason_primary'],
            'evidence' => $result['evidence'],
            'pairing_count' => $result['pairing_count'],
            'projected_cpw' => $result['projected_cpw'],
            'checked_at' => now(),
        ]);
    }
}
