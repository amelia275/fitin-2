<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class LogWearRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'worn_on' => ['nullable', 'date'],
            'note' => ['nullable', 'string', 'max:1000'],
            'client_event_id' => ['nullable', 'string', 'max:255'],
        ];
    }
}
