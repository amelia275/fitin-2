<?php

namespace App\Jobs;

use App\Models\InsightSnapshot;
use App\Services\InsightsService;
use Carbon\Carbon;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class ComputeMonthlyInsights implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public readonly int $userId,
        public readonly string $month,
    ) {}

    public function handle(InsightsService $insights): void
    {
        $month = Carbon::parse($this->month.'-01');
        $payload = $insights->calculate($this->userId, $month);

        InsightSnapshot::updateOrCreate(
            ['user_id' => $this->userId, 'month' => $month->format('Y-m')],
            ['payload' => $payload, 'computed_at' => now()],
        );
    }
}
