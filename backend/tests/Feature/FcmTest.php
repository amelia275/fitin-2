<?php

namespace Tests\Feature;

use App\Jobs\SendWashReminder;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Tests\TestCase;

class FcmTest extends TestCase
{
    use RefreshDatabase;

    public function test_daftar_perangkat_dan_hapus(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $register = $this->withToken($token)->postJson('/api/v1/devices', [
            'platform' => 'android',
            'token' => 'device-token-1',
        ]);
        $register->assertCreated()->assertJsonPath('data.platform', 'android');

        $this->withToken($token)->getJson('/api/v1/devices')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $id = $register->json('data.id');
        $this->withToken($token)->deleteJson('/api/v1/devices/'.$id)->assertOk();
        $this->assertDatabaseCount('devices', 0);
    }

    public function test_endpoint_test_tidak_error_tanpa_konfigurasi_fcm(): void
    {
        $user = User::factory()->create();
        $user->devices()->create([
            'platform' => 'web',
            'fcm_token' => 'device-token-2',
        ]);

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/devices/test')
            ->assertOk()
            ->assertJsonPath('data.sent', 0);
    }

    public function test_wear_memicu_pengingat_cuci(): void
    {
        Queue::fake();
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $item = $user->items()
            ->where('status', 'ready')
            ->whereHas('category', fn ($query) => $query->where('slug', 'tops'))
            ->firstOrFail();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/closet/'.$item->id.'/wear')
            ->assertOk();

        Queue::assertPushed(SendWashReminder::class, 1);
    }
}
