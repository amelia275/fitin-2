<?php

namespace App\Http\Resources;

use App\Services\CostPerWearService;
use App\Services\MediaUrlService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ItemResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /** @var MediaUrlService $media */
        $media = app(MediaUrlService::class);
        /** @var CostPerWearService $cost */
        $cost = app(CostPerWearService::class);

        return [
            'id' => $this->id,
            'name' => $this->name,
            'category' => [
                'id' => $this->category_id,
                'slug' => $this->category?->slug,
                'name' => $this->category?->name,
            ],
            'brand' => $this->brand,
            'price' => $this->price,
            'color_hex' => $this->color_hex,
            'color_name' => $this->color_name,
            'status' => $this->status?->value ?? $this->status,
            'wears_since_wash' => $this->wears_since_wash,
            'wears_count' => $this->wears()->count(),
            'cost_per_wear' => $cost->forItem($this->resource),
            'last_worn_at' => $this->last_worn_at?->toDateString(),
            'photo_url' => $media->signedUrl($this->photo_path),
            'thumb_url' => $media->signedUrl($this->photo_thumb_path),
            'added_at' => $this->added_at?->toISOString(),
        ];
    }
}
