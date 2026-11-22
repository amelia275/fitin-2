<?php

namespace App\Services;

use App\Models\Category;
use App\Models\Item;
use Illuminate\Database\Eloquent\Collection;

class StylistEngine
{
    private const CATEGORY_SLUGS = ['tops', 'bottoms', 'shoes', 'bags'];

    private const ROLES = ['top', 'bottom', 'shoes', 'bag'];

    private const TITLES = [
        'Light layers, tonal beige',
        'Soft neutrals for the afternoon',
        'Easy campus basics',
        'Quiet colour, clean lines',
    ];

    private const SCORES = [96, 94, 91, 88];

    /**
     * @param  Collection<int, Item>  $items
     * @param  array<string, mixed>  $weather
     * @return list<array<string, mixed>>
     */
    public function compose(
        Collection $items,
        string $brief,
        string $mood,
        array $weather,
    ): array {
        $categories = Category::all()->keyBy('slug');
        $ready = $items->where('status', 'ready')->values();
        $looks = [];

        for ($index = 0; $index < 4; $index++) {
            $pieces = [];
            foreach (self::CATEGORY_SLUGS as $roleIndex => $slug) {
                $categoryId = $categories->get($slug)?->id;
                $candidates = $ready->where('category_id', $categoryId)->values();
                if ($candidates->isEmpty()) {
                    continue;
                }
                $pieces[] = [
                    'item' => $candidates[($index + $roleIndex) % $candidates->count()],
                    'role' => self::ROLES[$roleIndex],
                ];
            }
            if (count($pieces) < 2) {
                continue;
            }

            $looks[] = [
                'position' => $index + 1,
                'title' => self::TITLES[$index],
                'context' => trim($brief.' · '.$weather['badge']),
                'match_score' => self::SCORES[$index],
                'mood' => $mood,
                'reasons' => [
                    'Breathable cotton for a humid '.$weather['temp'].'°C',
                    'Beige, rose and tan stay in one tonal family',
                    'Sneakers — campus days average 6k steps',
                ],
                'pieces' => $pieces,
            ];
        }

        return $looks;
    }
}
