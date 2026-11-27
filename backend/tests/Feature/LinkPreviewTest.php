<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class LinkPreviewTest extends TestCase
{
    use RefreshDatabase;

    public function test_preview_link_membaca_metadata_open_graph(): void
    {
        $user = User::factory()->create();
        Http::fake([
            'shop.example.com/*' => Http::response('
                <html><head>
                  <meta property="og:title" content="Rose Pleated Trousers">
                  <meta property="og:image" content="https://shop.example.com/img.jpg">
                  <meta property="product:price:amount" content="649000">
                </head><body></body></html>
            '),
        ]);

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/wishlist/link-preview', [
                'url' => 'https://shop.example.com/products/rose-trousers',
            ]);

        $response->assertOk()
            ->assertJsonPath('data.name', 'Rose Pleated Trousers')
            ->assertJsonPath('data.price', 649000)
            ->assertJsonPath('data.site', 'shop.example.com');
    }

    public function test_url_private_ditolak(): void
    {
        $user = User::factory()->create();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/wishlist/link-preview', [
                'url' => 'http://127.0.0.1/admin',
            ])
            ->assertOk()
            ->assertJsonPath('data', null);
    }

    public function test_upload_foto_wishlist_tersimpan_privat(): void
    {
        Storage::fake('local');
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $save = $user->wishlistItems()->firstOrFail();

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->post('/api/v1/wishlist/'.$save->id.'/photo', [
                'photo' => UploadedFile::fake()->image('save.jpg'),
            ]);

        $response->assertCreated();
        Storage::disk('local')->assertExists($save->refresh()->photo_path);
        $this->assertStringContainsString('signature=', $response->json('data.photo_url'));
    }

    public function test_foto_dari_url_disimpan_privat(): void
    {
        Storage::fake('local');
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $save = $user->wishlistItems()->firstOrFail();

        Http::fake([
            'shop.example.com/img.jpg' => Http::response(
                UploadedFile::fake()->image('img.jpg')->getContent(),
                200,
                ['Content-Type' => 'image/jpeg'],
            ),
        ]);

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/wishlist/'.$save->id.'/photo-from-url', [
                'url' => 'https://shop.example.com/img.jpg',
            ])
            ->assertCreated();

        Storage::disk('local')->assertExists($save->refresh()->photo_path);
    }
}
