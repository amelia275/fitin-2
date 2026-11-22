<?php

namespace Database\Factories;

use App\ItemSource;
use App\ItemStatus;
use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Item>
 */
class ItemFactory extends Factory
{
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'category_id' => Category::factory(),
            'name' => fake()->words(3, true),
            'brand' => null,
            'price' => fake()->numberBetween(50_000, 900_000),
            'color_hex' => '#EFE6DA',
            'color_name' => 'Ivory',
            'color_family' => 'neutral',
            'descriptor' => 'light',
            'status' => ItemStatus::Ready,
            'wears_since_wash' => 0,
            'last_worn_at' => null,
            'source' => ItemSource::Photo,
            'added_at' => now()->subDays(fake()->numberBetween(1, 200)),
        ];
    }
}
