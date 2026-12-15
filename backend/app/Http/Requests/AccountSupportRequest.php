<?php

namespace App\Http\Requests;

class AccountSupportRequest extends ContactRequest
{
    public function rules(): array
    {
        $rules = parent::rules();
        unset($rules['subject'], $rules['phone']);

        return $rules;
    }
}
