<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    use RefreshDatabase;

    public function test_profile_membutuhkan_token(): void
    {
        $this->getJson('/api/v1/profile')->assertUnauthorized();
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    public function test_profile_menampilkan_statistik_dari_seeder(): void
    {
        // "wears_logged" dihitung untuk bulan berjalan; kunci waktunya supaya
        // test tidak berubah saat tanggal sistem berganti bulan.
        $this->travelTo(Carbon::parse('2026-11-28 12:00:00'));
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)
            ->getJson('/api/v1/profile')
            ->assertOk()
            ->assertJsonPath('data.name', 'Ayu Prameswari')
            ->assertJsonPath('data.stats.items', 42)
            ->assertJsonPath('data.stats.wears_logged', 86)
            ->assertJsonPath('data.stats.saves', 3)
            ->assertJsonPath('data.currency', 'IDR');
    }

    public function test_profile_bisa_diupdate(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)
            ->patchJson('/api/v1/profile', [
                'name' => 'Budi Santoso',
                'city' => 'Bandung',
                'currency' => 'IDR',
                'locale' => 'id',
                'sizes' => ['top' => 'L'],
                'notifications_enabled' => false,
            ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Budi Santoso')
            ->assertJsonPath('data.city', 'Bandung')
            ->assertJsonPath('data.locale', 'id')
            ->assertJsonPath('data.notifications_enabled', false);

        $this->assertSame(['top' => 'L'], $user->refresh()->sizes);
    }

    public function test_update_menolak_email_duplikat(): void
    {
        $user = User::factory()->create();
        $other = User::factory()->create(['email' => 'other@example.com']);
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)
            ->patchJson('/api/v1/profile', ['email' => $other->email])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['email']);
    }
}
