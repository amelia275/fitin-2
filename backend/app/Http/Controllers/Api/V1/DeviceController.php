<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\RegisterDeviceRequest;
use App\Models\Device;
use App\Services\FcmService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DeviceController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return response()->json([
            'data' => $request->user()->devices()->get(['id', 'platform', 'created_at']),
        ]);
    }

    public function register(RegisterDeviceRequest $request): JsonResponse
    {
        $device = Device::updateOrCreate(
            ['fcm_token' => $request->string('token')->toString()],
            [
                'user_id' => $request->user()->id,
                'platform' => $request->string('platform')->toString(),
            ],
        );

        return response()->json([
            'data' => [
                'id' => $device->id,
                'platform' => $device->platform,
            ],
        ], 201);
    }

    public function destroy(Request $request, Device $device): JsonResponse
    {
        if ($device->user_id !== $request->user()->id) {
            abort(403);
        }

        $device->delete();

        return response()->json(['message' => 'Device removed']);
    }

    public function test(Request $request, FcmService $fcm): JsonResponse
    {
        $sent = $fcm->sendToUser(
            $request->user(),
            'FitIn',
            'Push notification aktif.',
            ['type' => 'test'],
        );

        return response()->json(['data' => ['sent' => $sent]]);
    }
}
