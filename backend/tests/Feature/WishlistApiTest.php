<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\User;
use App\Models\WishlistItem;
use App\WishlistVerdict;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class WishlistApiTest extends TestCase
{
    use RefreshDatabase;

    private function demoUser(): User
    {
        $this->seed(DemoSeeder::class);

        return User::where('email', 'ayu.prameswari@gmail.com')->firstOrFail();
    }

    public function test_daftar_save_berisi_tiga_item(): void
    {
        $user = $this->demoUser();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/wishlist')
            ->assertOk()
            ->assertJsonPath('meta.total', 3);
    }

    public function test_check_menghasilkan_verdict_skip_dan_bukti(): void
    {
        $user = $this->demoUser();

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/wishlist/check', [
                'name' => 'Rose Pleated Trousers',
                'price' => 649000,
                'color_name' => 'Rose',
            ]);

        $response->assertOk()
            ->assertJsonPath('data.verdict', WishlistVerdict::Skip->value)
            ->assertJsonPath('data.evidence.0', 'Pairs with 32 pieces you own')
            ->assertJsonPath('data.projected_cpw', 54083);

        $this->assertSame(3, $user->wishlistItems()->count());
    }

    public function test_check_url_tidak_valid_ditolak(): void
    {
        $user = $this->demoUser();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/wishlist/check', [
                'name' => 'Unknown',
                'url' => 'not a url',
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['url']);
    }

    public function test_simpan_save_baru_dan_keep_anyway(): void
    {
        $user = $this->demoUser();
        $category = Category::where('slug', 'outerwear')->firstOrFail();
        $token = $user->createToken('test')->plainTextToken;

        $response = $this->withToken($token)
            ->postJson('/api/v1/wishlist', [
                'name' => 'Cream Linen Blazer',
                'category_id' => $category->id,
                'price' => 549000,
            ]);
        $response->assertCreated()->assertJsonPath('data.verdict', 'unchecked');

        $id = $response->json('data.id');
        $this->withToken($token)
            ->patchJson('/api/v1/wishlist/'.$id, ['kept_anyway' => true])
            ->assertOk()
            ->assertJsonPath('data.kept_anyway', true);

        $this->assertSame(4, $user->wishlistItems()->count());
    }

    public function test_buy_memindahkan_item_ke_closet(): void
    {
        $user = $this->demoUser();
        $save = $user->wishlistItems()->where('verdict', 'worth_it')->firstOrFail();

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/wishlist/'.$save->id.'/buy');

        $response->assertCreated()
            ->assertJsonPath('summary.items', 43)
            ->assertJsonPath('summary.saves', 2)
            ->assertJsonPath('item.status', 'ready');

        $this->assertNotNull($save->refresh()->purchased_at);
        $this->assertTrue($user->items()->where('name', $save->name)->exists());
    }

    public function test_save_user_lain_tidak_bisa_diakses(): void
    {
        $user = $this->demoUser();
        $other = User::factory()->create();
        $foreign = WishlistItem::factory()->for($other)->create();

        $this->withToken($user->createToken('test')->plainTextToken)
            ->getJson('/api/v1/wishlist/'.$foreign->id)
            ->assertForbidden();
    }
}
