<?php

namespace App\Http\Controllers\Api;

use App\Contracts\Services\AuthServiceInterface;
use App\Http\Controllers\Controller;
use App\Http\Requests\ChangePasswordRequest;
use App\Http\Requests\ForgotPasswordRequest;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\ResetPasswordRequest;
use App\Http\Requests\UpdateProfileRequest;
use Illuminate\Http\Request;

class AuthController extends Controller
{
    public function __construct(private AuthServiceInterface $auth)
    {
    }

    public function login(LoginRequest $request)
    {
        return $this->auth->login($request->validated('email'), $request->validated('password'), (string) $request->ip());
    }

    public function forgotPassword(ForgotPasswordRequest $request): array
    {
        $this->auth->requestReset($request->validated('email'));

        return ['message' => 'If your account is active, check your inbox and spam folder for a reset link.'];
    }

    public function resetPassword(ResetPasswordRequest $request): array
    {
        $this->auth->resetPassword($request->validated(), (string) $request->ip());

        return ['message' => 'Password updated. Sign in again with your new password.'];
    }

    public function me(Request $request)
    {
        return $this->auth->profile($request->user());
    }

    public function logout(Request $request)
    {
        $this->auth->logout($request->user());

        return ['message' => 'Logged out.'];
    }

    public function updateProfile(UpdateProfileRequest $request)
    {
        return $this->auth->updateProfile($request->user(), $request->validated());
    }

    public function changePassword(ChangePasswordRequest $request)
    {
        $this->auth->changePassword($request->user(), $request->validated('current_password'), $request->validated('password'));

        return ['message' => 'Password changed successfully.'];
    }
}
