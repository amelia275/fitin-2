<?php

namespace App\Services;

use App\Models\SocialIdentity;
use App\Models\User;
use App\SocialProvider;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class SocialAuthService
{
    /**
     * Menautkan identitas sosial ke akun yang sudah ada bila email sama,
     * atau membuat akun baru. Tidak pernah membuat akun duplikat (R-1.10).
     *
     * @param  array{provider_user_id: string, email: ?string, name: ?string}  $profile
     * @return array{user: User, token: string, linked: bool}
     */
    public function link(SocialProvider $provider, array $profile): array
    {
        $providerUserId = (string) ($profile['provider_user_id'] ?? '');
        $email = $profile['email'] ?? null;
        if (($email === null || $email === '') && $provider === SocialProvider::Apple) {
            $email = $providerUserId.'@privaterelay.appleid.com';
        }

        $identity = SocialIdentity::where('provider', $provider->value)
            ->where('provider_user_id', $providerUserId)
            ->first();

        if ($identity !== null) {
            $user = $identity->user;

            return [
                'user' => $user,
                'token' => $user->createToken('fitin-app')->plainTextToken,
                'linked' => true,
            ];
        }

        $user = User::whereRaw('LOWER(email) = ?', [strtolower((string) $email)])->first();
        $linked = $user !== null;

        if ($user === null) {
            $user = User::create([
                'name' => $profile['name'] ?: explode('@', (string) $email)[0],
                'email' => $email,
                'password' => Hash::make(Str::random(40)),
                'email_verified_at' => now(),
                'timezone' => 'Asia/Jakarta',
                'currency' => 'IDR',
                'locale' => 'en',
            ]);
        }

        SocialIdentity::create([
            'user_id' => $user->id,
            'provider' => $provider->value,
            'provider_user_id' => $providerUserId,
            'email' => $email,
        ]);

        return [
            'user' => $user,
            'token' => $user->createToken('fitin-app')->plainTextToken,
            'linked' => $linked,
        ];
    }
}
