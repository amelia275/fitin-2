<?php

namespace App\Http\Resources;

use App\Services\MediaUrlService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class WishlistItemResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /** @var MediaUrlService $media */
        $media = app(MediaUrlService::class);

        return [
            'id' => $this->id,
            'name' => $this->name,
            'category' => [
                'id' => $this->category_id,
                'slug' => $this->category?->slug,
            ],
            'brand' => $this->brand,
            'price' => $this->price,
            'url' => $this->url,
            'photo_url' => $media->signedUrl($this->photo_path),
            'color_hex' => $this->color_hex,
            'color_name' => $this->color_name,
            'verdict' => $this->verdict?->value ?? $this->verdict,
            'reason_primary' => $this->reason_primary,
            'evidence' => $this->evidence,
            'pairing_count' => $this->pairing_count,
            'projected_cpw' => $this->projected_cpw,
            'kept_anyway' => $this->kept_anyway,
            'checked_at' => $this->checked_at?->toISOString(),
            'purchased_at' => $this->purchased_at?->toISOString(),
            'saved_at' => $this->created_at?->toISOString(),
        ];
    }
}
