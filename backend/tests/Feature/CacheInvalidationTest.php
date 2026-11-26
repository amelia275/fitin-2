<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\User;
use App\Services\AppCacheService;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class CacheInvalidationTest extends TestCase
{
    use RefreshDatabase;

    public function test_mutasi_menghapus_cache_home_summary_dan_insight(): void
    {
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $token = $user->createToken('test')->plainTextToken;
        $cache = app(AppCacheService::class);

        $this->withToken($token)->getJson('/api/v1/home')->assertOk();
        $this->withToken($token)->getJson('/api/v1/closet/summary')->assertOk();
        $this->withToken($token)->getJson('/api/v1/insights')->assertOk();

        $this->assertTrue(Cache::has($cache->homeKey($user->id)));
        $this->assertTrue(Cache::has($cache->summaryKey($user->id)));
        $this->assertTrue(Cache::has($cache->insightsKey($user->id, now()->format('Y-m'))));

        $category = Category::where('slug', 'tops')->firstOrFail();
        $this->withToken($token)->postJson('/api/v1/closet', [
            'name' => 'Cache Buster Shirt',
            'category' => $category->slug,
        ])->assertCreated();

        $this->assertFalse(Cache::has($cache->homeKey($user->id)));
        $this->assertFalse(Cache::has($cache->summaryKey($user->id)));
        $this->assertFalse(Cache::has($cache->insightsKey($user->id, now()->format('Y-m'))));
    }
}
