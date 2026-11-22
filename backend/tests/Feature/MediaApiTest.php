<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\MediaUrlService;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class MediaApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_foto_privat_hanya_bisa_diakses_lewat_url_bertanda_tangan(): void
    {
        $this->seed(DemoSeeder::class);
        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
        $item = $user->items()->firstOrFail();
        $path = 'photos/'.$user->id.'/test.png';
        Storage::disk('local')->put($path, 'fake-image-content');
        $item->update(['photo_path' => $path]);

        $url = app(MediaUrlService::class)->signedUrl($path);
        $this->assertNotNull($url);

        $this->get($url)->assertOk();
        $this->get('/api/v1/media?path='.urlencode($path))->assertForbidden();
    }

    public function test_url_tanpa_tanda_tangan_ditolak(): void
    {
        $this->get('/api/v1/media?path=photos%2F1%2Fmissing.png')
            ->assertForbidden();
    }

    public function test_path_di_luar_folder_foto_ditolak(): void
    {
        $url = app(MediaUrlService::class)->signedUrl('secret/config.env');
        $this->get($url)->assertNotFound();
    }
}
