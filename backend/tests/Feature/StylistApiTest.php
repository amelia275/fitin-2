<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StylistApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_compose_menghasilkan_empat_look_dari_item_ready(): void
    {
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)
            ->getJson('/api/v1/stylist/weather')
            ->assertOk()
            ->assertJsonPath('data.temp', 28);

        $response = $this->withToken($token)
            ->postJson('/api/v1/stylist/compose', [
                'brief' => 'Campus · 8am–3pm',
                'mood' => 'minimal',
            ]);

        $response->assertOk()
            ->assertJsonCount(4, 'data.looks')
            ->assertJsonPath('data.looks.0.match_score', 96)
            ->assertJsonCount(4, 'data.looks.0.items')
            ->assertJsonPath('data.looks.0.items.0.role', 'top');
    }

    public function test_compose_menolak_brief_kosong(): void
    {
        $user = User::factory()->create();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/stylist/compose', ['brief' => ''])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['brief']);
    }
}
