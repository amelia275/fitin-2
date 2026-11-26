<?php

namespace App\Jobs;

use App\Models\User;
use App\Services\FcmService;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;

class SendWashReminder implements ShouldQueue
{
    use Dispatchable;
    use InteractsWithQueue;
    use Queueable;
    use SerializesModels;

    public function __construct(
        public readonly int $userId,
        public readonly string $itemName,
    ) {}

    public function handle(FcmService $fcm): void
    {
        $user = User::find($this->userId);
        if ($user === null) {
            return;
        }

        $fcm->sendToUser(
            $user,
            'Time to wash',
            "{$this->itemName} needs a wash.",
            ['type' => 'wash_reminder'],
        );
    }
}
