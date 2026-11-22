<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreItemRequest extends FormRequest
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
            'name' => ['required', 'string', 'max:255'],
            'category_id' => ['sometimes', 'required_without:category', 'exists:categories,id'],
            'category' => ['sometimes', 'required_without:category_id', 'in:tops,bottoms,shoes,bags,outerwear'],
            'brand' => ['nullable', 'string', 'max:255'],
            'price' => ['nullable', 'integer', 'min:0'],
            'color_hex' => ['nullable', 'string', 'max:9'],
            'color_name' => ['nullable', 'string', 'max:64'],
            'status' => ['sometimes', 'in:ready,needs_wash,in_laundry'],
        ];
    }
}
