<?php

namespace App\Services;

use App\Models\Item;

class CostPerWearService
{
    public function forItem(Item $item): ?int
    {
        if ($item->price === null || $item->price <= 0) {
            return null;
        }

        $wears = $item->wears()->count();
        if ($wears === 0) {
            return null;
        }

        return (int) round($item->price / $wears);
    }
}
