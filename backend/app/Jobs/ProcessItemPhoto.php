<?php

namespace App\Jobs;

use App\Models\Item;
use App\Services\ColorNamer;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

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

        $item->photo_path = $this->path;
        $item->photo_thumb_path = $this->path;
        if ($this->colorHex !== null) {
            $item->color_hex = $this->colorHex;
            $item->color_name = $colorNamer->name($this->colorHex);
        }
        $item->save();
    }
}
