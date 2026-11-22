<?php

namespace App\Services;

use App\Models\Category;
use App\Models\Item;
use App\WishlistVerdict;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Str;

class WishlistChecker
{
    /** @var array<string, list<string>> */
    private const KEYWORDS = [
        'bottoms' => ['trousers', 'pants', 'jeans', 'skirt', 'shorts', 'wide-leg'],
        'shoes' => ['sneaker', 'loafer', 'boot', 'sandal', 'flat', 'heel'],
        'bags' => ['bag', 'tote', 'clutch', 'crossbody'],
        'outerwear' => ['blazer', 'coat', 'jacket', 'trench', 'cardigan', 'vest'],
    ];

    /** @var array<string, int> */
    private const BASELINE = [
        'tops' => 40,
        'bottoms' => 12,
        'shoes' => 60,
        'outerwear' => 8,
        'bags' => 190,
    ];

    private const AVERAGE_CPW = 92000;

    /**
     * @param  array<string, mixed>  $input
     * @param  Collection<int, Item>  $closetItems
     * @return array<string, mixed>
     */
    public function check(array $input, Collection $closetItems): array
    {
        $name = strtolower(trim((string) ($input['name'] ?? '')));
        $slug = $this->inferCategory($name);
        $category = Category::where('slug', $slug)->first();
        $price = isset($input['price']) ? (int) $input['price'] : null;
        $color = strtolower((string) ($input['color_name'] ?? $this->colorFromName($name)));

        $duplicate = null;
        foreach ($closetItems as $item) {
            if ($category === null || $item->category_id !== $category->id) {
                continue;
            }
            if ($this->similarity($name, $color, $item) >= 0.55) {
                $duplicate = $item;
                break;
            }
        }

        $pairing = $category === null
            ? 0
            : $closetItems->where('category_id', '!=', $category->id)->count();
        $baseline = self::BASELINE[$slug] ?? 12;
        $projectedCpw = $price !== null && $price > 0
            ? (int) round($price / $baseline)
            : null;

        if ($duplicate !== null) {
            $verdict = WishlistVerdict::Skip;
            $reason = 'Near-duplicate of '.$duplicate->name.'.';
        } elseif ($pairing >= 3 && $projectedCpw !== null && $projectedCpw <= self::AVERAGE_CPW) {
            $verdict = WishlistVerdict::WorthIt;
            $reason = "Pairs with {$pairing} pieces and stays under your average cost per wear.";
        } else {
            $verdict = WishlistVerdict::Unchecked;
            $reason = 'Not enough data yet.';
        }

        return [
            'category_id' => $category?->id,
            'verdict' => $verdict,
            'reason_primary' => $reason,
            'pairing_count' => $pairing,
            'projected_cpw' => $projectedCpw,
            'evidence' => [
                "Pairs with {$pairing} pieces you own",
                $duplicate !== null
                    ? 'Near-duplicate of '.$duplicate->name.', worn '.$duplicate->wears()->count().'×'
                    : 'No near-duplicates found in your closet',
                $projectedCpw !== null
                    ? 'Rp '.number_format($projectedCpw, 0, ',', '.')." per wear if worn {$baseline}× a year"
                    : 'Add a price to project cost per wear',
            ],
        ];
    }

    private function inferCategory(string $name): string
    {
        foreach (self::KEYWORDS as $slug => $keywords) {
            foreach ($keywords as $keyword) {
                if (Str::contains($name, $keyword)) {
                    return $slug;
                }
            }
        }

        return 'tops';
    }

    private function colorFromName(string $name): string
    {
        foreach (['ivory', 'cream', 'white', 'sand', 'beige', 'tan', 'camel', 'olive', 'sage', 'rose', 'terracotta', 'navy', 'grey', 'black'] as $color) {
            if (Str::contains($name, $color)) {
                return $color;
            }
        }

        return 'sand';
    }

    private function similarity(string $name, string $color, Item $item): float
    {
        $score = 0.0;
        if (strtolower((string) $item->color_name) === $color) {
            $score += 0.4;
        }
        foreach (explode(' ', $name) as $word) {
            if (strlen($word) > 3 && Str::contains(strtolower($item->name), $word)) {
                $score += 0.3;
            }
        }

        return $score;
    }
}
