<?php

namespace Database\Factories;

use App\Models\Item;
use App\Models\User;
use App\Models\Wear;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Wear>
 */
class WearFactory extends Factory
{
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'item_id' => Item::factory(),
            'worn_on' => fake()->date(),
            'note' => null,
            'client_event_id' => fake()->unique()->uuid(),
        ];
    }
}
