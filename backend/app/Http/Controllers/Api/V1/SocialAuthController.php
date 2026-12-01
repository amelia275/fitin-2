<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\SocialAuthService;
use App\SocialProvider;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Laravel\Socialite\Facades\Socialite;

class SocialAuthController extends Controller
{
    public function redirect(string $provider): JsonResponse
    {
        $socialProvider = $this->parseProvider($provider);
        $redirect = Socialite::driver($socialProvider->value)->redirect();

        return response()->json(['data' => ['url' => $redirect->getTargetUrl()]]);
    }

    public function callback(
        string $provider,
        Request $request,
        SocialAuthService $socialAuth,
    ): JsonResponse {
        $socialProvider = $this->parseProvider($provider);
        $socialUser = Socialite::driver($socialProvider->value)->user();

        $result = $socialAuth->link($socialProvider, [
            'provider_user_id' => (string) $socialUser->getId(),
            'email' => $socialUser->getEmail(),
            'name' => $socialUser->getName(),
        ]);

        $frontendCallback = config('services.social.frontend_callback');
        if (is_string($frontendCallback) && $frontendCallback !== '') {
            $separator = str_contains($frontendCallback, '?') ? '&' : '?';

            return redirect()->away(
                $frontendCallback.$separator.'token='.rawurlencode($result['token']).'&provider='.$socialProvider->value,
            );
        }

        return response()->json([
            'data' => [
                'id' => $result['user']->id,
                'name' => $result['user']->name,
                'email' => $result['user']->email,
                'linked_existing_account' => $result['linked'],
                'token' => $result['token'],
            ],
        ]);
    }

    private function parseProvider(string $provider): SocialProvider
    {
        foreach (SocialProvider::cases() as $case) {
            if ($case->value === $provider) {
                return $case;
            }
        }

        throw ValidationException::withMessages([
            'provider' => ['Unsupported social provider.'],
        ]);
    }
}
