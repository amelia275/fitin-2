<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\SocialAuthService;
use App\SocialProvider;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SocialAuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_link_google_membuat_user_dan_identitas_baru(): void
    {
        $result = app(SocialAuthService::class)->link(SocialProvider::Google, [
            'provider_user_id' => 'google-123',
            'email' => 'new@example.com',
            'name' => 'New User',
        ]);

        $this->assertSame('new@example.com', $result['user']->email);
        $this->assertFalse($result['linked']);
        $this->assertDatabaseHas('social_identities', [
            'provider' => 'google',
            'provider_user_id' => 'google-123',
        ]);
        $this->assertDatabaseCount('users', 1);
    }

    public function test_email_sudah_terdaftar_ditautkan_tidak_diduplikasi(): void
    {
        $existing = User::factory()->create(['email' => 'same@example.com']);

        $result = app(SocialAuthService::class)->link(SocialProvider::Google, [
            'provider_user_id' => 'google-456',
            'email' => 'SAME@example.com',
            'name' => 'Diabaikan',
        ]);

        $this->assertTrue($result['linked']);
        $this->assertSame($existing->id, $result['user']->id);
        $this->assertDatabaseCount('users', 1);
        $this->assertDatabaseHas('social_identities', ['provider_user_id' => 'google-456']);
    }

    public function test_redirect_google_menghasilkan_url_persetujuan(): void
    {
        $response = $this->getJson('/api/v1/auth/social/google/redirect');

        $response->assertOk();
        $this->assertStringStartsWith(
            'https://accounts.google.com/',
            $response->json('data.url'),
        );
    }

    public function test_provider_apple_tidak_lagi_didukung(): void
    {
        $this->getJson('/api/v1/auth/social/apple/redirect')
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['provider']);

        $this->assertDatabaseCount('users', 0);
    }

    public function test_provider_tidak_dikenal_ditolak(): void
    {
        $this->getJson('/api/v1/auth/social/unknown/redirect')
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['provider']);
    }
}
