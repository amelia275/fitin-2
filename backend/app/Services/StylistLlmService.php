<?php

namespace App\Services;

use App\Models\Item;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class StylistLlmService
{
    /**
     * Dipakai controller untuk menandai engine mana yang menghasilkan look.
     */
    public bool $used = false;

    /** @var array<string, string> */
    private const ROLES = [
        'tops' => 'top',
        'bottoms' => 'bottom',
        'shoes' => 'shoes',
        'bags' => 'bag',
        'outerwear' => 'top',
    ];

    /**
     * @param  Collection<int, Item>  $items
     * @param  array<string, mixed>  $weather
     * @return list<array<string, mixed>>|null
     */
    public function compose(
        Collection $items,
        string $brief,
        string $mood,
        array $weather,
    ): ?array {
        $this->used = false;

        if (! config('stylist.llm.enabled') || ! config('stylist.llm.gemini.key')) {
            return null;
        }

        $ready = $items->where('status', 'ready')->values();
        if ($ready->isEmpty()) {
            return null;
        }

        $catalog = $ready->map(fn (Item $item): array => [
            'id' => $item->id,
            'name' => $item->name,
            'category' => $item->category?->slug ?? '',
            'color' => $item->color_name,
            'price' => $item->price,
        ])->values()->all();

        $prompt = implode("\n", [
            'You are a fashion stylist for FitIn, a personal closet app.',
            'Choose outfits ONLY from the CATALOG below. Never invent item IDs.',
            'Make 4 distinct looks. Each look uses at most one item per category.',
            'Write short, specific reasons (max 12 words each) about weather, colour, and occasion.',
            'Return ONLY valid JSON with this shape:',
            '{"looks":[{"title":"string","item_ids":[1,2,3],"reasons":["string","string"],"match_score":92}]}',
            '',
            'BRIEF: '.$brief,
            'MOOD: '.$mood,
            'WEATHER: '.$weather['badge'],
            'CATALOG: '.json_encode($catalog),
        ]);

        try {
            $model = config('stylist.llm.gemini.model', 'gemini-2.0-flash');
            $key = config('stylist.llm.gemini.key');

            $response = Http::timeout(60)
                ->post(
                    "https://generativelanguage.googleapis.com/v1beta/models/{$model}:generateContent?key={$key}",
                    [
                        'contents' => [[
                            'parts' => [['text' => $prompt]],
                        ]],
                        'generationConfig' => [
                            'responseMimeType' => 'application/json',
                            'temperature' => 0.7,
                            'maxOutputTokens' => 2048,
                        ],
                    ],
                )
                ->throw();

            $text = $response->json('candidates.0.content.parts.0.text');
            if (! is_string($text)) {
                return null;
            }

            $decoded = json_decode($text, true);
            $looks = $decoded['looks'] ?? null;
            if (! is_array($looks)) {
                return null;
            }

            $byId = $ready->keyBy('id');
            $result = [];

            foreach ($looks as $look) {
                if (! is_array($look)) {
                    continue;
                }

                $pieces = [];
                $seenRoles = [];
                foreach ($look['item_ids'] ?? [] as $itemId) {
                    $item = $byId->get((int) $itemId);
                    if ($item === null) {
                        continue;
                    }
                    $role = self::ROLES[$item->category?->slug ?? ''] ?? 'top';
                    if (isset($seenRoles[$role])) {
                        continue;
                    }
                    $seenRoles[$role] = true;
                    $pieces[] = ['item' => $item, 'role' => $role];
                }

                if (count($pieces) < 2) {
                    continue;
                }

                $reasons = [];
                foreach ($look['reasons'] ?? [] as $reason) {
                    if (! is_string($reason) || trim($reason) === '') {
                        continue;
                    }
                    $reasons[] = trim($reason);
                }

                $result[] = [
                    'position' => count($result) + 1,
                    'title' => is_string($look['title'] ?? null) && $look['title'] !== ''
                        ? $look['title']
                        : 'A look from your closet',
                    'context' => trim($brief.' · '.$weather['badge']),
                    'match_score' => max(60, min(99, (int) ($look['match_score'] ?? 88))),
                    'mood' => $mood,
                    'reasons' => $reasons === [] ? ['Picked from pieces you already own'] : array_slice($reasons, 0, 3),
                    'pieces' => $pieces,
                ];

                if (count($result) >= 4) {
                    break;
                }
            }

            if ($result === []) {
                return null;
            }

            $this->used = true;

            return $result;
        } catch (\Throwable $error) {
            Log::warning('Stylist LLM gagal, pakai rule-based: '.$error->getMessage());

            return null;
        }
    }
}
