<?php

namespace App\Services;

class ColorNamer
{
    /** @var array<string, string> */
    private const PALETTE = [
        'Ivory' => '#EFE6DA',
        'Cream' => '#F2E8D5',
        'White' => '#F7F5F2',
        'Sand' => '#E3D3BC',
        'Beige' => '#D6C3A8',
        'Tan' => '#C9A87C',
        'Camel' => '#B98C63',
        'Olive' => '#7C7A55',
        'Sage' => '#A8B49A',
        'Rose' => '#C98F86',
        'Terracotta' => '#B4694E',
        'Navy' => '#4A5468',
        'Grey' => '#9A9A96',
        'Black' => '#211C29',
    ];

    public function name(string $hex): string
    {
        $hex = strtoupper(ltrim($hex, '#'));
        if (strlen($hex) !== 6) {
            return 'Sand';
        }

        $target = [
            hexdec(substr($hex, 0, 2)),
            hexdec(substr($hex, 2, 2)),
            hexdec(substr($hex, 4, 2)),
        ];
        $best = 'Sand';
        $bestDistance = PHP_INT_MAX;

        foreach (self::PALETTE as $name => $candidate) {
            $rgb = [
                hexdec(substr($candidate, 1, 2)),
                hexdec(substr($candidate, 3, 2)),
                hexdec(substr($candidate, 5, 2)),
            ];
            $distance = 0;
            for ($channel = 0; $channel < 3; $channel++) {
                $distance += ($target[$channel] - $rgb[$channel]) ** 2;
            }
            if ($distance < $bestDistance) {
                $bestDistance = $distance;
                $best = $name;
            }
        }

        return $best;
    }
}
