<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ClosetApiTest extends TestCase
{
    use RefreshDatabase;

    private function demoUser(): User
    {
        $this->seed(DemoSeeder::class);

        return User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
    }

    public function test_summary_menjumlah_42_28_9_5(): void
    {
        $user = $this->demoUser();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/closet/summary')
            ->assertOk()
            ->assertJsonPath('total', 42)
            ->assertJsonPath('ready', 28)
            ->assertJsonPath('needs_wash', 9)
            ->assertJsonPath('in_laundry', 5);
    }

    public function test_filter_kategori_dan_pencarian(): void
    {
        $user = $this->demoUser();
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)
            ->getJson('/api/v1/closet?category=tops')
            ->assertOk()
            ->assertJsonPath('meta.total', 12);

        $this->withToken($token)
            ->getJson('/api/v1/closet?search=Sneakers')
            ->assertOk()
            ->assertJsonPath('meta.total', 1);
    }

    public function test_buat_item_baru_dan_scope_user(): void
    {
        $user = $this->demoUser();
        $category = Category::where('slug', 'tops')->firstOrFail();

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/closet', [
                'name' => 'New Shirt',
                'category_id' => $category->id,
                'price' => 150000,
                'color_hex' => '#C98F86',
            ]);

        $response->assertCreated()->assertJsonPath('data.name', 'New Shirt');
        $this->assertSame(43, $user->items()->count());
        $this->assertSame('Rose', $response->json('data.color_name'));
    }

    public function test_item_user_lain_tidak_bisa_diakses(): void
    {
        $user = $this->demoUser();
        $other = User::factory()->create();
        $foreignItem = Item::factory()->for($other)->create();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/closet/'.$foreignItem->id)
            ->assertForbidden();
    }

    public function test_log_wear_mengubah_status_menjadi_needs_wash(): void
    {
        $user = $this->demoUser();
        $item = $user->items()
            ->where('status', 'ready')
            ->whereHas('category', fn ($query) => $query->where('slug', 'tops'))
            ->firstOrFail();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/closet/'.$item->id.'/wear', [
                'client_event_id' => 'test-wear-1',
            ])
            ->assertOk()
            ->assertJsonPath('data.status', 'needs_wash');

        $this->assertDatabaseCount('wears', 87);
    }

    public function test_tandai_dicuci_kembali_ke_ready(): void
    {
        $user = $this->demoUser();
        $item = $user->items()->where('status', 'needs_wash')->firstOrFail();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/closet/'.$item->id.'/wash')
            ->assertOk()
            ->assertJsonPath('data.status', 'ready')
            ->assertJsonPath('data.wears_since_wash', 0);
    }

    public function test_hapus_item_juga_menghapus_wear_log(): void
    {
        $user = $this->demoUser();
        $item = $user->items()->firstOrFail();
        $wearCount = $item->wears()->count();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->deleteJson('/api/v1/closet/'.$item->id)
            ->assertOk();

        $this->assertDatabaseCount('wears', 86 - $wearCount);
    }
}
