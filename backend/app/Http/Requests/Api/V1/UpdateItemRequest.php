<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateItemRequest extends FormRequest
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
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'category_id' => ['sometimes', 'exists:categories,id'],
            'category' => ['sometimes', 'in:tops,bottoms,shoes,bags,outerwear'],
            'brand' => ['sometimes', 'nullable', 'string', 'max:255'],
            'price' => ['sometimes', 'nullable', 'integer', 'min:0'],
            'color_hex' => ['sometimes', 'nullable', 'string', 'max:9'],
            'color_name' => ['sometimes', 'nullable', 'string', 'max:64'],
            'status' => ['sometimes', 'in:ready,needs_wash,in_laundry'],
        ];
    }
}
