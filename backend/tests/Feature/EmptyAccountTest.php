<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class EmptyAccountTest extends TestCase
{
    use RefreshDatabase;

    public function test_database_seeder_tidak_membuat_data_pengguna(): void
    {
        $this->seed();

        $this->assertDatabaseCount('categories', 5);
        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('items', 0);
        $this->assertDatabaseCount('wishlist_items', 0);
        $this->assertDatabaseCount('wears', 0);
    }

    public function test_akun_baru_mulai_dari_lemari_dan_wishlist_kosong(): void
    {
        $email = 'empty-'.Str::lower(Str::random(8)).'@example.com';
        $register = $this->postJson('/api/v1/auth/register', [
            'name' => 'New User',
            'email' => $email,
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);
        $register->assertCreated();

        $headers = ['Authorization' => 'Bearer '.$register->json('token')];

        $this->withHeaders($headers)->getJson('/api/v1/closet')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->withHeaders($headers)->getJson('/api/v1/closet/summary')
            ->assertOk()
            ->assertJsonPath('total', 0)
            ->assertJsonPath('ready', 0)
            ->assertJsonPath('needs_wash', 0)
            ->assertJsonPath('in_laundry', 0);

        $this->withHeaders($headers)->getJson('/api/v1/wishlist')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->withHeaders($headers)->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('data.stats.total', 0)
            ->assertJsonPath('data.wishlist.count', 0)
            ->assertJsonCount(0, 'data.recent_items');

        $this->withHeaders($headers)->getJson('/api/v1/insights')
            ->assertOk()
            ->assertJsonPath('data.wears_logged', 0)
            ->assertJsonCount(0, 'data.most_worn')
            ->assertJsonCount(0, 'data.idle_items');

        $this->withHeaders($headers)->getJson('/api/v1/profile')
            ->assertOk()
            ->assertJsonPath('data.stats.items', 0)
            ->assertJsonPath('data.stats.saves', 0);
    }
}
