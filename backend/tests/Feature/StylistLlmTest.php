<?php

namespace Tests\Feature;

use App\ItemStatus;
use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use Database\Seeders\CategorySeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class StylistLlmTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        config([
            'stylist.llm.enabled' => true,
            'stylist.llm.gemini.key' => 'test-key',
            'stylist.llm.gemini.model' => 'gemini-2.0-flash',
        ]);
    }

    /** @return array<int, int> */
    private function itemsFor(User $user): array
    {
        $this->seed(CategorySeeder::class);

        $ids = [];
        foreach (['tops', 'bottoms', 'shoes', 'bags'] as $slug) {
            $category = Category::where('slug', $slug)->firstOrFail();
            $ids[] = Item::factory()->create([
                'user_id' => $user->id,
                'category_id' => $category->id,
                'status' => ItemStatus::Ready,
            ])->id;
        }

        return $ids;
    }

    public function test_llm_menghasilkan_look_dari_item_user(): void
    {
        $user = User::factory()->create();
        $ids = $this->itemsFor($user);

        $llmText = json_encode([
            'looks' => [
                [
                    'title' => 'LLM curated look',
                    'item_ids' => [$ids[0], $ids[1], $ids[2]],
                    'reasons' => ['Light layers for the heat', 'Tonal beige stays calm', 'Sneakers suit campus'],
                    'match_score' => 97,
                ],
                [
                    'title' => 'Second LLM look',
                    'item_ids' => [$ids[0], $ids[1], $ids[3]],
                    'reasons' => ['Breathable for 28C', 'Warm neutral palette'],
                    'match_score' => 91,
                ],
            ],
        ]);

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response([
                'candidates' => [[
                    'content' => ['parts' => [['text' => $llmText]]],
                ]],
            ]),
        ]);

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/stylist/compose', [
                'brief' => 'Campus presentation',
                'mood' => 'minimal',
            ]);

        $response->assertOk()
            ->assertJsonCount(2, 'data.looks')
            ->assertJsonPath('data.looks.0.title', 'LLM curated look')
            ->assertJsonPath('data.looks.0.match_score', 97)
            ->assertJsonPath('data.looks.0.reasons.0', 'Light layers for the heat');

        $this->assertDatabaseHas('look_sets', [
            'user_id' => $user->id,
            'engine' => 'llm_gemini',
        ]);
    }

    public function test_respons_invalid_jatuh_ke_rule_based(): void
    {
        $user = User::factory()->create();
        $this->itemsFor($user);

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response([
                'candidates' => [[
                    'content' => ['parts' => [['text' => 'not json']]],
                ]],
            ]),
        ]);

        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/stylist/compose', [
                'brief' => 'Campus presentation',
                'mood' => 'minimal',
            ]);

        $response->assertOk()->assertJsonCount(4, 'data.looks');

        $this->assertDatabaseHas('look_sets', [
            'user_id' => $user->id,
            'engine' => 'rule_based',
        ]);
    }
}
