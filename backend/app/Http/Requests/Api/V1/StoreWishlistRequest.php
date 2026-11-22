<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreWishlistRequest extends FormRequest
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
            'price' => ['nullable', 'integer', 'min:0'],
            'url' => ['nullable', 'url', 'max:2048'],
            'color_name' => ['nullable', 'string', 'max:64'],
            'verdict' => ['sometimes', 'in:worth_it,unchecked,skip'],
        ];
    }
}
