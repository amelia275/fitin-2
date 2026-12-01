<?php

namespace Tests\Feature;

use App\Models\InsightSnapshot;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class InsightsApiTest extends TestCase
{
    use RefreshDatabase;

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    public function test_insights_menghitung_dari_data_demo(): void
    {
        // Seeder memakai tanggal relatif terhadap "hari ini". Kunci di akhir
        // November supaya angknya tidak bergeser saat suite jalan di bulan lain.
        $this->travelTo(Carbon::parse('2026-11-28 12:00:00'));
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/insights')
            ->assertOk()
            ->assertJsonPath('data.looks_worn', 18)
            ->assertJsonPath('data.wears_logged', 86)
            ->assertJsonCount(4, 'data.weekly')
            ->assertJsonCount(3, 'data.most_worn')
            ->assertJsonCount(3, 'data.idle_items');

        $this->assertDatabaseCount('insight_snapshots', 1);
        $this->assertNotNull(InsightSnapshot::first()->payload['avg_cost_per_wear']);
    }

    public function test_insights_bisa_meminta_bulan_lain(): void
    {
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $month = now()->subMonth()->format('Y-m');

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/insights?month='.$month)
            ->assertOk()
            ->assertJsonPath('data.month', $month);
    }
}
