<?php

namespace Database\Factories;

use App\Models\Category;
use App\Models\User;
use App\Models\WishlistItem;
use App\WishlistVerdict;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<WishlistItem>
 */
class WishlistItemFactory extends Factory
{
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'name' => fake()->words(3, true),
            'category_id' => Category::factory(),
            'price' => fake()->numberBetween(100_000, 2_000_000),
            'verdict' => WishlistVerdict::Unchecked,
            'pairing_count' => 0,
            'kept_anyway' => false,
        ];
    }
}
