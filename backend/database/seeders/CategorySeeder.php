<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['slug' => 'tops', 'name' => 'Tops', 'wash_threshold' => 1],
            ['slug' => 'bottoms', 'name' => 'Bottoms', 'wash_threshold' => 3],
            ['slug' => 'shoes', 'name' => 'Shoes', 'wash_threshold' => 6],
            ['slug' => 'bags', 'name' => 'Bags', 'wash_threshold' => null],
            ['slug' => 'outerwear', 'name' => 'Outerwear', 'wash_threshold' => 8],
        ];

        foreach ($categories as $category) {
            Category::updateOrCreate(['slug' => $category['slug']], $category);
        }
    }
}
