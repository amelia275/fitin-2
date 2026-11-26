<?php

namespace App\Jobs;

use App\Models\Item;
use App\Services\ColorNamer;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Storage;
use Intervention\Image\Drivers\Gd\Driver;
use Intervention\Image\Format;
use Intervention\Image\ImageManager;
use Intervention\Image\Interfaces\ImageInterface;

class ProcessItemPhoto implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public readonly int $itemId,
        public readonly string $path,
        public readonly ?string $colorHex = null,
    ) {}

    public function handle(ColorNamer $colorNamer): void
    {
        $item = Item::find($this->itemId);
        if ($item === null) {
            return;
        }

        $bytes = Storage::disk('local')->get($this->path);
        if ($bytes === null) {
            return;
        }

        $manager = ImageManager::usingDriver(Driver::class);
        $original = $manager->decodeBinary($bytes);

        $directory = dirname($this->path);
        $filename = pathinfo($this->path, PATHINFO_FILENAME);
        Storage::disk('local')->makeDirectory($directory);

        $mainPath = "{$directory}/{$filename}-main.jpg";
        $thumbPath = "{$directory}/{$filename}-thumb.jpg";

        // Re-encode JPEG membuang metadata EXIF (termasuk GPS).
        (clone $original)
            ->scaleDown(width: 1440)
            ->encodeUsingFormat(Format::JPEG, quality: 82)
            ->save(Storage::disk('local')->path($mainPath));

        (clone $original)
            ->cover(400, 400)
            ->encodeUsingFormat(Format::JPEG, quality: 80)
            ->save(Storage::disk('local')->path($thumbPath));

        $hex = $this->colorHex ?? $this->dominantHex(clone $original);

        $item->photo_path = $mainPath;
        $item->photo_thumb_path = $thumbPath;
        $item->color_hex = $hex;
        $item->color_name = $colorNamer->name($hex);
        $item->save();

        $item->photos()->update(['path' => $mainPath]);
    }

    private function dominantHex(ImageInterface $image): string
    {
        $tiny = $image->resize(1, 1)
            ->encodeUsingFormat(Format::JPEG, quality: 100)
            ->toBase64();
        $gd = imagecreatefromstring(base64_decode($tiny));
        if ($gd === false) {
            return '#EFE6DA';
        }

        $rgb = imagecolorat($gd, 0, 0);
        $red = ($rgb >> 16) & 0xFF;
        $green = ($rgb >> 8) & 0xFF;
        $blue = $rgb & 0xFF;
        imagedestroy($gd);

        return sprintf('#%02X%02X%02X', $red, $green, $blue);
    }
}
