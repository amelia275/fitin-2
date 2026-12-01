<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    public function run(): void
    {
        // Hanya data referensi. Data lemari/wishlist sengaja kosong supaya
        // pengguna baru benar-benar mulai dari nol. DemoSeeder tetap ada
        // sebagai fixture eksplisit untuk test dan demo lokal.
        $this->call(CategorySeeder::class);
    }
}
