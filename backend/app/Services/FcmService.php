<?php

namespace App\Services;

use App\Models\User;
use Firebase\JWT\JWT;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class FcmService
{
    private const TOKEN_URI = 'https://oauth2.googleapis.com/token';

    private const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

    /** Kirim notifikasi ke semua perangkat user. Mengembalikan jumlah pesan terkirim. */
    public function sendToUser(
        User $user,
        string $title,
        string $body,
        array $data = [],
    ): int {
        if (! $user->notifications_enabled) {
            return 0;
        }

        $tokens = $user->devices()->pluck('fcm_token')->all();
        if ($tokens === []) {
            return 0;
        }

        $account = $this->serviceAccount();
        if ($account === null) {
            return 0;
        }
        $accessToken = $this->accessToken($account);
        if ($accessToken === null) {
            return 0;
        }

        $projectId = (string) config('services.fcm.project_id');
        $sent = 0;

        foreach ($tokens as $token) {
            try {
                Http::withToken($accessToken)->post(
                    "https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send",
                    [
                        'message' => [
                            'token' => $token,
                            'notification' => ['title' => $title, 'body' => $body],
                            'data' => array_map('strval', $data),
                        ],
                    ],
                )->throw();
                $sent++;
            } catch (\Throwable $error) {
                Log::warning('FCM gagal: '.$error->getMessage());
            }
        }

        return $sent;
    }

    /** @return array{project_id: string, client_email: string, private_key: string}|null */
    private function serviceAccount(): ?array
    {
        $raw = config('services.fcm.service_account');
        $path = config('services.fcm.service_account_path');

        if (! is_string($raw) && is_string($path) && $path !== '' && file_exists($path)) {
            $raw = file_get_contents($path);
        }
        if (! is_string($raw) || $raw === '') {
            return null;
        }

        $decoded = json_decode($raw, true);
        if (! is_array($decoded)) {
            return null;
        }

        foreach (['project_id', 'client_email', 'private_key'] as $field) {
            if (! isset($decoded[$field]) || ! is_string($decoded[$field])) {
                return null;
            }
        }

        return [
            'project_id' => $decoded['project_id'],
            'client_email' => $decoded['client_email'],
            'private_key' => $decoded['private_key'],
        ];
    }

    /** @param array{project_id: string, client_email: string, private_key: string} $account */
    private function accessToken(array $account): ?string
    {
        return Cache::remember('fcm.access_token', now()->addMinutes(50), function () use ($account): ?string {
            try {
                $assertion = JWT::encode([
                    'iss' => $account['client_email'],
                    'scope' => self::SCOPE,
                    'aud' => self::TOKEN_URI,
                    'iat' => time(),
                    'exp' => time() + 3600,
                ], $account['private_key'], 'RS256');

                $response = Http::asForm()->post(self::TOKEN_URI, [
                    'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                    'assertion' => $assertion,
                ])->throw();

                return $response->json('access_token');
            } catch (\Throwable $error) {
                Log::warning('FCM access token gagal: '.$error->getMessage());

                return null;
            }
        });
    }
}
