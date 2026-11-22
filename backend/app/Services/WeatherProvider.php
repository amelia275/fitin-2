<?php

namespace App\Services;

class WeatherProvider
{
    /**
     * Sementara memakai konteks cuaca statis sesuai desain (PRD §8.6 meminta
     * proxy Open-Meteo di server). Bisa diganti provider nyata lewat container.
     *
     * @return array{temp: float, desc: string, badge: string}
     */
    public function current(): array
    {
        return [
            'temp' => 28.0,
            'desc' => 'humid',
            'badge' => '28°C · Humid',
        ];
    }
}
