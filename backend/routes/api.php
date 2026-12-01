<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\ClosetController;
use App\Http\Controllers\Api\V1\DeviceController;
use App\Http\Controllers\Api\V1\HomeController;
use App\Http\Controllers\Api\V1\InsightsController;
use App\Http\Controllers\Api\V1\MediaController;
use App\Http\Controllers\Api\V1\ProfileController;
use App\Http\Controllers\Api\V1\SocialAuthController;
use App\Http\Controllers\Api\V1\StylistController;
use App\Http\Controllers\Api\V1\WishlistController;
use Illuminate\Support\Facades\Route;

Route::prefix('auth')->group(function (): void {
    Route::middleware('throttle:10,1')->group(function (): void {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
        // Socialite menyimpan `state` di session, jadi dua route ini
        // memakai middleware web (StartSession) meski berada di prefix api/v1.
        Route::get('/social/{provider}/redirect', [SocialAuthController::class, 'redirect'])
            ->middleware('web');
        Route::get('/social/{provider}/callback', [SocialAuthController::class, 'callback'])
            ->middleware('web');
    });
});

Route::get('/health', fn () => response()->json([
    'status' => 'ok',
    'time' => now()->toIso8601String(),
]));

Route::get('/media', [MediaController::class, 'show'])
    ->middleware('signed')
    ->name('api.v1.media.show');

Route::middleware('auth:sanctum')->group(function (): void {
    Route::prefix('auth')->group(function (): void {
        Route::get('/me', [AuthController::class, 'me']);
        Route::post('/logout', [AuthController::class, 'logout']);
    });

    Route::prefix('profile')->group(function (): void {
        Route::get('/', [ProfileController::class, 'show']);
        Route::patch('/', [ProfileController::class, 'update']);
    });

    Route::prefix('devices')->group(function (): void {
        Route::get('/', [DeviceController::class, 'index']);
        Route::post('/', [DeviceController::class, 'register']);
        Route::delete('/{device}', [DeviceController::class, 'destroy']);
        Route::post('/test', [DeviceController::class, 'test']);
    });

    Route::get('/home', [HomeController::class, 'index']);
    Route::get('/insights', [InsightsController::class, 'index']);
    Route::get('/stylist/weather', [StylistController::class, 'weather']);
    Route::post('/stylist/compose', [StylistController::class, 'compose']);
    Route::post('/stylist/looks/{look}/wear', [StylistController::class, 'wearLook']);

    Route::prefix('closet')->group(function (): void {
        Route::get('/', [ClosetController::class, 'index']);
        Route::get('/summary', [ClosetController::class, 'summary']);
        Route::get('/wears', [ClosetController::class, 'wears']);
        Route::post('/', [ClosetController::class, 'store']);
        Route::get('/{item}', [ClosetController::class, 'show']);
        Route::patch('/{item}', [ClosetController::class, 'update']);
        Route::delete('/{item}', [ClosetController::class, 'destroy']);
        Route::post('/{item}/wear', [ClosetController::class, 'wear']);
        Route::post('/{item}/wash', [ClosetController::class, 'wash']);
        Route::post('/{item}/photos', [ClosetController::class, 'uploadPhoto']);
    });

    Route::prefix('wishlist')->group(function (): void {
        Route::get('/', [WishlistController::class, 'index']);
        Route::post('/check', [WishlistController::class, 'check']);
        Route::post('/link-preview', [WishlistController::class, 'previewLink']);
        Route::post('/', [WishlistController::class, 'store']);
        Route::get('/{item}', [WishlistController::class, 'show']);
        Route::patch('/{item}', [WishlistController::class, 'update']);
        Route::delete('/{item}', [WishlistController::class, 'destroy']);
        Route::post('/{item}/buy', [WishlistController::class, 'buy']);
        Route::post('/{item}/photo', [WishlistController::class, 'uploadPhoto']);
        Route::post('/{item}/photo-from-url', [WishlistController::class, 'photoFromUrl']);
    });
});
