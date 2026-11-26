<?php

namespace Tests\Feature;

use App\Jobs\ProcessItemPhoto;
use App\Models\Item;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class ImageProcessingTest extends TestCase
{
    use RefreshDatabase;

    public function test_job_membuat_main_dan_thumb_serta_warna_dominan(): void
    {
        Storage::fake('local');

        $gd = imagecreatetruecolor(1200, 800);
        imagefill($gd, 0, 0, imagecolorallocate($gd, 201, 143, 134));
        ob_start();
        imagejpeg($gd, null, 90);
        $bytes = ob_get_clean();
        imagedestroy($gd);

        $item = Item::factory()->create();
        $path = 'photos/'.$item->user_id.'/upload.jpg';
        Storage::disk('local')->put($path, $bytes);

        ProcessItemPhoto::dispatch($item->id, $path);

        $main = 'photos/'.$item->user_id.'/upload-main.jpg';
        $thumb = 'photos/'.$item->user_id.'/upload-thumb.jpg';

        Storage::disk('local')->assertExists($main);
        Storage::disk('local')->assertExists($thumb);

        $mainSize = getimagesize(Storage::disk('local')->path($main));
        $thumbSize = getimagesize(Storage::disk('local')->path($thumb));

        $this->assertSame(1200, $mainSize[0]);
        $this->assertSame(400, $thumbSize[0]);
        $this->assertSame(400, $thumbSize[1]);

        $item->refresh();
        $this->assertSame($main, $item->photo_path);
        $this->assertSame($thumb, $item->photo_thumb_path);
        $this->assertNotNull($item->color_hex);
    }
}
