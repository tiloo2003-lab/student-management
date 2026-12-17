<?php

namespace App\Repositories;

use App\Contracts\Repositories\UserRepositoryInterface;
use App\Models\User;

class UserRepository extends BaseRepository implements UserRepositoryInterface
{
    protected string $model = User::class;

    public function findByEmail(string $email, bool $lock = false): ?User
    {
        return User::where('email', $email)->when($lock, fn ($query) => $query->lockForUpdate())->first();
    }

    public function withProfile(User $user): User
    {
        return $user->load(['teacher.department:id,name', 'student.schoolClass:id,code,name']);
    }

    public function issueToken(User $user, string $name): string
    {
        return $user->createToken($name, ['*'], now()->addHours(8))->plainTextToken;
    }

    public function revokeCurrentToken(User $user): void
    {
        $user->currentAccessToken()?->delete();
    }

    public function revokeTokens(User $user, bool $keepCurrent = false): void
    {
        $current = $keepCurrent ? $user->currentAccessToken() : null;
        $tokens = $user->tokens();
        if ($current instanceof \Laravel\Sanctum\PersonalAccessToken) {
            $tokens->whereKeyNot($current->getKey());
        }

        $tokens->delete();
    }

    public function refresh(User $user): User
    {
        return $user->fresh();
    }
}
