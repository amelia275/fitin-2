<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\ItemStatus;
use App\Models\Item;
use App\Models\User;
use App\Models\WishlistItem;
use App\Services\AppCacheService;
use App\Services\CostPerWearService;
use App\Services\MediaUrlService;
use App\Services\WeatherProvider;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class HomeController extends Controller
{
    public function index(
        Request $request,
        WeatherProvider $weather,
        CostPerWearService $costPerWear,
        MediaUrlService $media,
        AppCacheService $cache,
    ): JsonResponse {
        $user = $request->user();

        return response()->json([
            'data' => $cache->remember(
                $cache->homeKey($user->id),
                fn (): array => $this->payload($user, $weather, $costPerWear, $media),
            ),
        ]);
    }

    /** @return array<string, mixed> */
    private function payload(
        User $user,
        WeatherProvider $weather,
        CostPerWearService $costPerWear,
        MediaUrlService $media,
    ): array {
        $items = Item::where('user_id', $user->id)->get();
        $saves = WishlistItem::where('user_id', $user->id)->whereNull('purchased_at')->get();
        $ready = $items->where('status', ItemStatus::Ready)->count();
        $weatherData = $weather->current();

        return [
            'user' => [
                'name' => explode(' ', $user->name)[0],
                'avatar_url' => $media->signedUrl($user->avatar_path),
            ],
            'date' => now()->translatedFormat('l, d F'),
            'weather' => $weatherData['badge'],
            'stats' => [
                'total' => $items->count(),
                'ready' => $ready,
                'needs_wash' => $items->where('status', ItemStatus::NeedsWash)->count(),
                'in_laundry' => $items->where('status', ItemStatus::InLaundry)->count(),
            ],
            'hero' => [
                [
                    'eyebrow' => "TODAY'S EDIT",
                    'title' => 'A light edit for a humid day',
                    'cta' => 'See the looks',
                    'route' => '/stylist',
                ],
                [
                    'eyebrow' => 'FROM YOUR WISHLIST',
                    'title' => 'One tote, 3 ways',
                    'cta' => 'See the looks',
                    'route' => '/wishlist',
                ],
                [
                    'eyebrow' => 'AI STYLIST',
                    'title' => "Styling {$ready} pieces",
                    'cta' => 'Ask for a look',
                    'route' => '/stylist',
                ],
            ],
            'wishlist' => [
                'count' => $saves->count(),
                'total_value' => $saves->sum('price'),
                'top_photo_url' => $media->signedUrl($saves->first()?->photo_path),
            ],
            'stylist_prompt' => [
                'title' => 'Not sure what to wear?',
                'body' => "I'll style it from {$ready} ready pieces.",
                'route' => '/stylist',
            ],
            'recent_items' => $items->sortByDesc('last_worn_at')->take(3)->map(fn (Item $item) => [
                'id' => $item->id,
                'name' => $item->name,
                'photo_url' => $media->signedUrl($item->photo_path),
                'cost_per_wear' => $costPerWear->forItem($item),
            ])->values()->all(),
        ];
    }
}
