<?php

namespace Tests\Feature;

use App\ItemStatus;
use App\Models\User;
use App\WishlistVerdict;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DemoSeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_demo_seeder_membuat_data_sesuai_desain(): void
    {
        $this->seed(DemoSeeder::class);

        $user = User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();

        $this->assertDatabaseCount('categories', 5);
        $this->assertDatabaseCount('items', 42);
        $this->assertDatabaseCount('wears', 86);
        $this->assertDatabaseCount('look_sets', 3);
        $this->assertDatabaseCount('looks', 12);
        $this->assertDatabaseCount('look_items', 48);
        $this->assertDatabaseCount('wishlist_items', 3);
        $this->assertDatabaseCount('insight_snapshots', 1);

        $this->assertSame(
            28,
            $user->items()->where('status', ItemStatus::Ready->value)->count(),
        );
        $this->assertSame(
            9,
            $user->items()->where('status', ItemStatus::NeedsWash->value)->count(),
        );
        $this->assertSame(
            5,
            $user->items()->where('status', ItemStatus::InLaundry->value)->count(),
        );
        $this->assertSame(18, $user->wears()->distinct('worn_on')->count('worn_on'));
        $this->assertSame(
            1,
            $user->wishlistItems()->where('verdict', WishlistVerdict::WorthIt->value)->count(),
        );
    }

    public function test_demo_seeder_bisa_dijalankan_ulang(): void
    {
        $this->seed(DemoSeeder::class);
        $this->seed(DemoSeeder::class);

        $this->assertDatabaseCount('items', 42);
        $this->assertDatabaseCount('wears', 86);
        $this->assertDatabaseCount('wishlist_items', 3);
    }
}
