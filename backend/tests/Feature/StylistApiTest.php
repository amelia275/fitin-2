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
            ->assertJsonPath('data.looks.0.items.0.role', 'top')
            ->assertJsonStructure(['data' => ['look_set_id', 'looks']]);

        $this->assertDatabaseCount('look_sets', 4);
        $this->assertDatabaseCount('looks', 16);
        $this->assertDatabaseCount('look_items', 64);
    }

    public function test_wear_look_mencatat_semua_item(): void
    {
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $token = $user->createToken('test')->plainTextToken;

        $compose = $this->withToken($token)
            ->postJson('/api/v1/stylist/compose', [
                'brief' => 'Campus · 8am–3pm',
                'mood' => 'minimal',
            ]);
        $lookId = $compose->json('data.looks.0.id');

        $response = $this->withToken($token)
            ->postJson('/api/v1/stylist/looks/'.$lookId.'/wear');

        $response->assertOk()
            ->assertJsonPath('data.pieces', 4)
            ->assertJsonPath('data.message', 'Look logged');

        $this->assertDatabaseCount('wears', 90);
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
