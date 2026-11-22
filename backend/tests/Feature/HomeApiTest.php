<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class HomeApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_home_menampilkanangka_yang_sama_dengan_closet(): void
    {
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('data.user.name', 'Ayu')
            ->assertJsonPath('data.stats.total', 42)
            ->assertJsonPath('data.stats.ready', 28)
            ->assertJsonPath('data.stats.needs_wash', 9)
            ->assertJsonPath('data.stats.in_laundry', 5)
            ->assertJsonPath('data.wishlist.count', 3)
            ->assertJsonPath('data.wishlist.total_value', 2447000)
            ->assertJsonCount(3, 'data.hero')
            ->assertJsonCount(3, 'data.recent_items');
    }

    public function test_home_membutuhkan_token(): void
    {
        $this->getJson('/api/v1/home')->assertUnauthorized();
    }
}
