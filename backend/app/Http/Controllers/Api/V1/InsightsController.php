<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Jobs\ComputeMonthlyInsights;
use App\Services\AppCacheService;
use App\Services\InsightsService;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class InsightsController extends Controller
{
    public function index(
        Request $request,
        InsightsService $insights,
        AppCacheService $cache,
    ): JsonResponse {
        $month = $request->string('month')->toString();
        $carbon = $month !== ''
            ? Carbon::parse($month.'-01')
            : now()->startOfMonth();
        $userId = $request->user()->id;
        $key = $cache->insightsKey($userId, $carbon->format('Y-m'));

        $payload = $cache->remember(
            $key,
            fn (): array => $insights->calculate($userId, $carbon),
        );

        // Cache di database untuk dipakai lintas perangkat (PRD R-7.7).
        ComputeMonthlyInsights::dispatch($request->user()->id, $carbon->format('Y-m'));

        return response()->json(['data' => $payload]);
    }
}
