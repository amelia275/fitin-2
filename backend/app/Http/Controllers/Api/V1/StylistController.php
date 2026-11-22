<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\ComposeLookRequest;
use App\Models\Item;
use App\Services\MediaUrlService;
use App\Services\StylistEngine;
use App\Services\WeatherProvider;
use Illuminate\Http\JsonResponse;

class StylistController extends Controller
{
    public function weather(WeatherProvider $weather): JsonResponse
    {
        return response()->json(['data' => $weather->current()]);
    }

    public function compose(
        ComposeLookRequest $request,
        StylistEngine $engine,
        WeatherProvider $weather,
        MediaUrlService $media,
    ): JsonResponse {
        $weatherData = $weather->current();
        $looks = $engine->compose(
            Item::where('user_id', $request->user()->id)->get(),
            $request->string('brief')->toString(),
            $request->string('mood')->toString() ?: 'minimal',
            $weatherData,
        );

        $payload = array_map(
            fn (array $look) => [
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
            ],
            $looks,
        );

        return response()->json([
            'data' => [
                'brief' => $request->string('brief')->toString(),
                'weather' => $weatherData['badge'],
                'looks' => $payload,
            ],
        ]);
    }
}
