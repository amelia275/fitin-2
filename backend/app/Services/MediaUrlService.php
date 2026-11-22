<?php

namespace App\Services;

use Illuminate\Support\Facades\URL;

class MediaUrlService
{
    public function signedUrl(?string $path, int $minutes = 15): ?string
    {
        if ($path === null || $path === '') {
            return null;
        }

        return URL::temporarySignedRoute(
            'api.v1.media.show',
            now()->addMinutes($minutes),
            ['path' => $path],
        );
    }
}
