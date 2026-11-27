<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class EndToEndTest extends TestCase
{
    use RefreshDatabase;

    public function test_alur_lengkap_dari_daftar_sampai_insight(): void
    {
        // Kategori diperlukan supaya slug bisa dipetakan ke category_id.
        $this->seed(\Database\Seeders\CategorySeeder::class);

        // 1. Daftar -> token.
        $email = 'e2e-'.Str::lower(Str::random(8)).'@example.com';
        $register = $this->postJson('/api/v1/auth/register', [
            'name' => 'E2E User',
            'email' => $email,
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);
        $register->assertCreated();
        $token = $register->json('token');
        $headers = ['Authorization' => 'Bearer '.$token];

        // 2. Profil awal kosong.
        $this->withHeaders($headers)->getJson('/api/v1/profile')
            ->assertOk()
            ->assertJsonPath('data.stats.items', 0)
            ->assertJsonPath('data.stats.saves', 0);

        // 3. Tambah item -> closet summary berubah.
        $item = $this->withHeaders($headers)->postJson('/api/v1/closet', [
            'name' => 'Test Shirt',
            'category' => 'tops',
            'price' => 250000,
            'color_hex' => '#C98F86',
        ]);
        $item->assertCreated();
        $itemId = $item->json('data.id');

        $this->withHeaders($headers)->getJson('/api/v1/closet/summary')
            ->assertOk()
            ->assertJsonPath('total', 1)
            ->assertJsonPath('ready', 1);

        // 4. Wear -> status cuci, lalu cuci -> ready lagi.
        $this->withHeaders($headers)->postJson('/api/v1/closet/'.$itemId.'/wear')
            ->assertOk()
            ->assertJsonPath('data.status', 'needs_wash');
        $this->withHeaders($headers)->postJson('/api/v1/closet/'.$itemId.'/wash')
            ->assertOk()
            ->assertJsonPath('data.status', 'ready');

        // 5. Cek wishlist (tanpa menyimpan).
        $check = $this->withHeaders($headers)->postJson('/api/v1/wishlist/check', [
            'name' => 'Rose Pleated Trousers',
            'price' => 649000,
            'color_name' => 'Rose',
        ]);
        $check->assertOk()->assertJsonCount(3, 'data.evidence');

        // 6. Simpan wishlist -> cek daftar -> beli.
        $save = $this->withHeaders($headers)->postJson('/api/v1/wishlist', [
            'name' => 'Rose Pleated Trousers',
            'category' => 'bottoms',
            'price' => 649000,
        ]);
        $save->assertCreated();
        $saveId = $save->json('data.id');

        $this->withHeaders($headers)->getJson('/api/v1/wishlist')
            ->assertOk()
            ->assertJsonPath('meta.total', 1);

        $this->withHeaders($headers)->postJson('/api/v1/wishlist/'.$saveId.'/buy')
            ->assertCreated()
            ->assertJsonPath('summary.items', 2)
            ->assertJsonPath('summary.saves', 0);

        // 7. Insight menghitung dari data nyata.
        $this->withHeaders($headers)->getJson('/api/v1/insights')
            ->assertOk()
            ->assertJsonPath('data.wears_logged', 1)
            ->assertJsonPath('data.looks_worn', 1);

        // 8. Update profil -> Home memakai nama baru (cache diinvalidasi).
        $this->withHeaders($headers)->patchJson('/api/v1/profile', [
            'name' => 'Renamed User',
        ])->assertOk();
        $this->withHeaders($headers)->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('data.user.name', 'Renamed');
    }
}
