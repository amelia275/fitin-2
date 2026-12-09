<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\ComposeLookRequest;
use App\ItemStatus;
use App\Jobs\ComputeMonthlyInsights;
use App\Jobs\SendWashReminder;
use App\LookSetStatus;
use App\Models\Item;
use App\Models\Look;
use App\Models\LookSet;
use App\Models\Wear;
use App\Services\AppCacheService;
use App\Services\MediaUrlService;
use App\Services\StylistEngine;
use App\Services\StylistLlmService;
use App\Services\WashStatusService;
use App\Services\WeatherProvider;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class StylistController extends Controller
{
    public function weather(WeatherProvider $weather): JsonResponse
    {
        return response()->json(['data' => $weather->current()]);
    }

    public function compose(
        ComposeLookRequest $request,
        StylistEngine $engine,
        StylistLlmService $llm,
        WeatherProvider $weather,
        MediaUrlService $media,
    ): JsonResponse {
        $weatherData = $weather->current();
        $brief = $request->string('brief')->toString();
        $mood = $request->string('mood')->toString() ?: 'minimal';

        $items = Item::where('user_id', $request->user()->id)->get();
        $looks = $llm->compose($items, $brief, $mood, $weatherData)
            ?? $engine->compose($items, $brief, $mood, $weatherData);
        $engineName = $llm->used ? 'llm_'.config('stylist.llm.provider', 'gemini') : 'rule_based';

        $payload = DB::transaction(function () use ($looks, $request, $brief, $mood, $weatherData, $media, $engineName): array {
            $set = LookSet::create([
                'user_id' => $request->user()->id,
                'brief' => $brief,
                'mood' => $mood,
                'weather_temp' => $weatherData['temp'],
                'weather_desc' => $weatherData['desc'],
                'status' => LookSetStatus::Suggested,
                'engine' => $engineName,
                'generated_at' => now(),
            ]);

            return [
                'look_set_id' => $set->id,
                'looks' => array_map(
                    function (array $look) use ($set, $media): array {
                        $saved = Look::create([
                            'look_set_id' => $set->id,
                            'position' => $look['position'],
                            'title' => $look['title'],
                            'context' => $look['context'],
                            'match_score' => $look['match_score'],
                            'reasons' => $look['reasons'],
                        ]);

                        foreach ($look['pieces'] as $piece) {
                            DB::table('look_items')->insert([
                                'look_id' => $saved->id,
                                'item_id' => $piece['item']->id,
                                'role' => $piece['role'],
                                'created_at' => now(),
                                'updated_at' => now(),
                            ]);
                        }

                        return [
                            'id' => $saved->id,
                            'position' => $look['position'],
                            'title' => $look['title'],
                            'context' => $look['context'],
                            'match_score' => $look['match_score'],
                            'mood' => $look['mood'],
                            'reasons' => $look['reasons'],
                            'items' => array_map(
                                fn (array $piece) => [
                                    'id' => $piece['item']->id,
                                    'name' => $piece['item']->name,
                                    'role' => $piece['role'],
                                    'photo_url' => $media->signedUrl($piece['item']->photo_path),
                                ],
                                $look['pieces'],
                            ),
                        ];
                    },
                    $looks,
                ),
            ];
        });

        return response()->json([
            'data' => [
                'brief' => $brief,
                'weather' => $weatherData['badge'],
                'look_set_id' => $payload['look_set_id'],
                'looks' => $payload['looks'],
            ],
        ]);
    }

    public function wearLook(
        Look $look,
        WashStatusService $washStatus,
    ): JsonResponse {
        $set = $look->set;
        if ($set === null || $set->user_id !== auth()->id()) {
            abort(403);
        }

        $items = $look->items;
        foreach ($items as $item) {
            Wear::create([
                'user_id' => $set->user_id,
                'item_id' => $item->id,
                'look_id' => $look->id,
                'worn_on' => now()->toDateString(),
                'client_event_id' => Str::uuid()->toString(),
            ]);
            $washStatus->afterWear($item);
            if ($item->status === ItemStatus::NeedsWash) {
                SendWashReminder::dispatch($set->user_id, $item->name);
            }
        }

        $set->status = LookSetStatus::Worn;
        $set->save();

        app(AppCacheService::class)->forgetUser($set->user_id);
        ComputeMonthlyInsights::dispatch($set->user_id, now()->format('Y-m'));

        return response()->json([
            'data' => [
                'look_id' => $look->id,
                'pieces' => $items->count(),
                'message' => 'Look logged',
            ],
        ]);
    }
}
