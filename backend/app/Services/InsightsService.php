<?php

namespace App\Services;

use App\Models\Item;
use App\Models\Wear;
use Carbon\Carbon;
use Illuminate\Support\Collection;

class InsightsService
{
    public function __construct(
        private readonly CostPerWearService $costPerWear,
    ) {}

    /**
     * @return array<string, mixed>
     */
    public function calculate(int $userId, Carbon $month): array
    {
        $start = $month->copy()->startOfMonth();
        $end = $month->copy()->endOfMonth();
        $previousStart = $start->copy()->subMonth();
        $previousEnd = $end->copy()->subMonth();

        $wears = Wear::where('user_id', $userId)
            ->whereBetween('worn_on', [$start->toDateString(), $end->toDateString()])
            ->get();
        $previousWears = Wear::where('user_id', $userId)
            ->whereBetween('worn_on', [$previousStart->toDateString(), $previousEnd->toDateString()])
            ->get();

        $items = Item::where('user_id', $userId)->get();
        $lookDays = $wears->pluck('worn_on')->unique()->count();
        $distinctItems = $wears->pluck('item_id')->filter()->unique()->count();

        $weekly = [0, 0, 0, 0];
        foreach ($wears as $wear) {
            $day = Carbon::parse($wear->worn_on);
            $week = min(3, max(0, (int) floor($day->day / 7)));
            $weekly[$week]++;
        }

        $currentCpw = $this->averageCpw($wears, $items);
        $previousCpw = $this->averageCpw($previousWears, $items);
        $delta = $previousCpw > 0
            ? (int) round(($currentCpw - $previousCpw) / $previousCpw * 100)
            : 0;

        $mostWorn = $wears->groupBy('item_id')
            ->map(fn ($logs, $itemId) => [
                'item' => $items->firstWhere('id', $itemId),
                'wears' => $logs->count(),
            ])
            ->filter(fn (array $row) => $row['item'] !== null)
            ->sortByDesc('wears')
            ->take(3)
            ->values()
            ->map(fn (array $row) => [
                'id' => $row['item']->id,
                'name' => $row['item']->name,
                'wears' => $row['wears'],
                'cost_per_wear' => $this->costPerWear->forItem($row['item']),
            ])
            ->all();

        $cutoff = $end->copy()->subDays(60);
        $idle = $items->filter(function (Item $item) use ($wears, $cutoff): bool {
            if ($item->added_at?->greaterThan($cutoff)) {
                return false;
            }
            $lastWorn = $wears->where('item_id', $item->id)->max('worn_on');

            return $lastWorn === null || Carbon::parse($lastWorn)->lessThan($cutoff);
        })->take(3)->map(fn (Item $item) => [
            'id' => $item->id,
            'name' => $item->name,
        ])->values()->all();

        return [
            'month' => $month->format('Y-m'),
            'looks_worn' => $lookDays,
            'wears_logged' => $wears->count(),
            'weekly' => $weekly,
            'utilization_percent' => $items->count() > 0
                ? (int) round($distinctItems / $items->count() * 100)
                : 0,
            'avg_cost_per_wear' => $currentCpw,
            'avg_cost_delta' => $delta,
            'most_worn' => $mostWorn,
            'idle_items' => $idle,
        ];
    }

    /** @param Collection<int, Wear> $wears */
    private function averageCpw($wears, $items): int
    {
        if ($wears->isEmpty()) {
            return 0;
        }
        $total = 0;
        foreach ($wears as $wear) {
            $total += $items->firstWhere('id', $wear->item_id)?->price ?? 0;
        }

        return (int) round($total / $wears->count());
    }
}
