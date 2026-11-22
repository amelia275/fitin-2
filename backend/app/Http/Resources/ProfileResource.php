<?php

namespace App\Http\Resources;

use App\Models\Wear;
use App\Models\WishlistItem;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProfileResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $wearsLogged = Wear::where('user_id', $this->id)
            ->whereYear('worn_on', now()->year)
            ->whereMonth('worn_on', now()->month)
            ->count();

        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'avatar_path' => $this->avatar_path,
            'city' => $this->city,
            'timezone' => $this->timezone,
            'currency' => $this->currency,
            'locale' => $this->locale,
            'sizes' => $this->sizes,
            'notifications_enabled' => $this->notifications_enabled,
            'member_since' => $this->created_at?->toISOString(),
            'stats' => [
                'items' => $this->items()->count(),
                'wears_logged' => $wearsLogged,
                'saves' => WishlistItem::where('user_id', $this->id)->count(),
            ],
        ];
    }
}
