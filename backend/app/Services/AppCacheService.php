<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;

class AppCacheService
{
    private const TTL_MINUTES = 5;

    public function homeKey(int $userId): string
    {
        return "home:{$userId}";
    }

    public function summaryKey(int $userId): string
    {
        return "closet:summary:{$userId}";
    }

    public function insightsKey(int $userId, string $month): string
    {
        return "insights:{$userId}:{$month}";
    }

    /**
     * @template T
     *
     * @param  callable(): T  $callback
     * @return T
     */
    public function remember(string $key, callable $callback): mixed
    {
        return Cache::remember($key, now()->addMinutes(self::TTL_MINUTES), $callback);
    }

    public function forgetUser(int $userId): void
    {
        Cache::forget($this->homeKey($userId));
        Cache::forget($this->summaryKey($userId));

        // Cache insight bulanan: hapus bulan berjalan dan bulan sebelumnya.
        foreach ([-1, 0, 1] as $offset) {
            Cache::forget($this->insightsKey($userId, now()->addMonths($offset)->format('Y-m')));
        }
    }
}
