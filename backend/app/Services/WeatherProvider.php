<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

class WeatherProvider
{
    /**
     * Konteks cuaca. Provider nyata memakai Open-Meteo tanpa API key;
     * kegagalan jaringan tidak boleh memblokir Stylist (PRD §8.6).
     *
     * @return array{temp: float, desc: string, badge: string}
     */
    public function current(): array
    {
        $fallback = [
            'temp' => 28.0,
            'desc' => 'humid',
            'badge' => '28°C · Humid',
        ];

        if (config('services.weather.provider', 'mock') !== 'open_meteo') {
            return $fallback;
        }

        try {
            $weather = Cache::remember('weather.current', now()->addMinutes(30), function (): array {
                $response = Http::timeout(5)->get('https://api.open-meteo.com/v1/forecast', [
                    'latitude' => config('services.weather.latitude', -6.2088),
                    'longitude' => config('services.weather.longitude', 106.8456),
                    'current' => 'temperature_2m,relative_humidity_2m',
                ])->throw();

                $current = $response->json('current', []);
                $temp = (float) ($current['temperature_2m'] ?? 28);
                $humidity = (int) ($current['relative_humidity_2m'] ?? 70);

                return [
                    'temp' => $temp,
                    'desc' => $humidity >= 70 ? 'humid' : 'clear',
                    'badge' => round($temp).'°C · '.($humidity >= 70 ? 'Humid' : 'Clear'),
                ];
            });

            return $weather;
        } catch (\Throwable) {
            return $fallback;
        }
    }
}
