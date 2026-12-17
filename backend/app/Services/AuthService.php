<?php

namespace App\Services;

use App\Contracts\Repositories\ActivityRepositoryInterface;
use App\Contracts\Repositories\UserRepositoryInterface;
use Illuminate\Support\Facades\Password;
use Symfony\Component\HttpKernel\Exception\ServiceUnavailableHttpException;
use App\Contracts\Services\AuthServiceInterface;
use App\Contracts\Support\LoginThrottleInterface;
use App\Contracts\Support\TransactionInterface;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService implements AuthServiceInterface
{
    public function __construct(
        private UserRepositoryInterface $users,
        private ActivityRepositoryInterface $activity,
        private LoginThrottleInterface $throttle,
        private TransactionInterface $transaction,
    ) {
    }

    public function login(string $email, string $password, string $ip = ''): array
    {
        $key = 'login|' . strtolower($email) . '|' . $ip;

        if ($this->throttle->isLocked($key)) {
            $max = (int) config('school.login_max_attempts');
            $minutes = $this->throttle->retryAfterMinutes($key);

            throw ValidationException::withMessages([
                'email' => ["Too many failed login attempts ({$max}). Please try again in {$minutes} minutes."],
            ]);
        }

        $user = $this->users->findByEmail($email);

        if (! $user || ! Hash::check($password, $user->password)) {
            $this->throttle->hit($key);

            throw ValidationException::withMessages(['email' => ['Incorrect email or password.']]);
        }

        if (! $user->canSignIn()) {
            throw ValidationException::withMessages(['email' => ['This account is locked. Contact school support below to request a review.']]);
        }

        $this->throttle->clear($key);
        $this->activity->record($user, 'Signed in');

        return [
            'token' => $this->users->issueToken($user, 'spa'),
            'user' => $this->profile($user),
        ];
    }

    public function requestReset(string $email): void
    {
        if (app()->isProduction() && (in_array(config('mail.default'), ['log', 'array'], true)
            || ! str_starts_with((string) config('app.frontend_url'), 'https://'))) {
            throw new ServiceUnavailableHttpException(null, 'Email recovery is unavailable. Please contact school support.');
        }

        if (! app()->isProduction() || ! str_ends_with(strtolower($email), '@school.test')) {
            try {
                Password::sendResetLink(['email' => $email, 'status' => 'active']);
            } catch (\Symfony\Component\Mailer\Exception\TransportExceptionInterface $error) {
                report($error);
            }
        }
    }

    public function resetPassword(array $credentials, string $ip): void
    {
        $this->transaction->run(function () use ($credentials, $ip): void {
            $user = $this->users->findByEmail($credentials['email'], lock: true);
            if (! $user?->canSignIn() || Password::reset($credentials + ['status' => 'active'], function (User $user, string $new) use ($ip): void {
                if (Hash::check($new, $user->password)) {
                    throw ValidationException::withMessages(['password' => ['Choose a different password.']]);
                }
                $this->users->update($user, ['password' => $new]);
                $this->users->revokeTokens($user);
                $this->throttle->clear('login|'.strtolower($user->email).'|'.$ip);
                $this->activity->record($user, 'Password reset');
            }) !== Password::PASSWORD_RESET) {
                throw ValidationException::withMessages(['token' => ['This link is invalid or expired. Request a new reset link.']]);
            }
        });
    }

    public function profile(User $user): array
    {
        return $this->users->withProfile($user)->toArray();
    }

    public function logout(User $user): void
    {
        $this->users->revokeCurrentToken($user);
    }

    public function updateProfile(User $user, array $data): array
    {
        $this->users->update($user, $data);

        return $this->profile($this->users->refresh($user));
    }

    public function changePassword(User $user, string $current, string $new): void
    {
        if (! Hash::check($current, $user->password)) {
            throw ValidationException::withMessages(['current_password' => ['The current password is incorrect.']]);
        }

        if (Hash::check($new, $user->password)) {
            throw ValidationException::withMessages(['password' => ['The new password must be different from the current password.']]);
        }

        $this->transaction->run(function () use ($user, $new) {
            $this->users->update($user, ['password' => $new]);
            $this->users->revokeTokens($user, keepCurrent: true);
        });
    }
}
