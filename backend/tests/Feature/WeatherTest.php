<?php

namespace Tests\Feature;

use App\Services\WeatherProvider;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class WeatherTest extends TestCase
{
    public function test_open_meteo_dipakai_saat_dikonfigurasi(): void
    {
        config([
            'services.weather.provider' => 'open_meteo',
            'cache.default' => 'array',
        ]);
        Http::fake([
            'api.open-meteo.com/*' => Http::response([
                'current' => [
                    'temperature_2m' => 31.2,
                    'relative_humidity_2m' => 78,
                ],
            ]),
        ]);

        $weather = app(WeatherProvider::class)->current();

        $this->assertSame(31.2, $weather['temp']);
        $this->assertSame('humid', $weather['desc']);
        $this->assertSame('31°C · Humid', $weather['badge']);
    }

    public function test_gagal_jaringan_memakai_fallback(): void
    {
        config([
            'services.weather.provider' => 'open_meteo',
            'cache.default' => 'array',
        ]);
        Http::fake(fn () => Http::response([], 500));

        $weather = app(WeatherProvider::class)->current();

        $this->assertSame(28.0, $weather['temp']);
        $this->assertSame('28°C · Humid', $weather['badge']);
    }
}
