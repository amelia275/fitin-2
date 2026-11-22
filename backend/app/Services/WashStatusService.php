<?php

namespace App\Services;

use App\ItemStatus;
use App\Models\Item;
use Illuminate\Support\Carbon;

class WashStatusService
{
    public function afterWear(Item $item, ?Carbon $at = null): void
    {
        $item->last_worn_at = $at ?? now();

        $threshold = $item->category->wash_threshold;
        if ($threshold !== null && $item->category->slug !== 'bags') {
            $item->wears_since_wash++;
            if ($item->wears_since_wash >= $threshold) {
                $item->status = ItemStatus::NeedsWash;
            }
        }

        $item->save();
    }

    public function markWashed(Item $item): void
    {
        $item->status = ItemStatus::Ready;
        $item->wears_since_wash = 0;
        $item->save();
    }
}
