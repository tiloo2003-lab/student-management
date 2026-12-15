<?php

namespace App\Http\Requests;

class ResetPasswordRequest extends ForgotPasswordRequest
{
    public function rules(): array
    {
        return parent::rules() + [
            'token' => ['required', 'string', 'max:255'],
            'password' => [...$this->accountPasswordRules(true), 'confirmed'],
        ];
    }
}
