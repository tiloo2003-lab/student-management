<?php

namespace App\Providers;

use App\Models\User;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\ServiceProvider;
use Laravel\Sanctum\PersonalAccessToken;
use Laravel\Sanctum\Sanctum;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
    }

    public function boot(): void
    {
        ResetPassword::createUrlUsing(static fn (User $user, string $token): string =>
            rtrim(config('app.frontend_url'), '/').'/reset-password#'.http_build_query([
                'token' => $token, 'email' => $user->getEmailForPasswordReset(),
            ])
        );

        User::updating(static function (User $user): void {
            if ($user->isDirty(['email', 'password', 'status'])) {
                $previous = clone $user;
                $previous->email = $user->getOriginal('email');
                Password::deleteToken($previous);
            }
        });
        User::deleting(static fn (User $user) => Password::deleteToken($user));

        Sanctum::authenticateAccessTokensUsing(
            static fn (PersonalAccessToken $token, bool $valid): bool => $valid && $token->tokenable?->canSignIn() === true
        );
    }
}
