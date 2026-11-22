<?php

namespace Database\Seeders;

use App\ItemSource;
use App\ItemStatus;
use App\LookSetStatus;
use App\Models\Category;
use App\Models\InsightSnapshot;
use App\Models\Item;
use App\Models\Look;
use App\Models\LookSet;
use App\Models\User;
use App\Models\Wear;
use App\Models\WishlistItem;
use App\WishlistVerdict;
use Illuminate\Database\Seeder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Hash;

class DemoSeeder extends Seeder
{
    public function run(): void
    {
        $this->call(CategorySeeder::class);

        $user = User::updateOrCreate(
            ['email' => 'ayu.prameswari@gmail.com'],
            [
                'name' => 'Ayu Prameswari',
                'password' => Hash::make('password123'),
                'city' => 'Jakarta',
                'timezone' => 'Asia/Jakarta',
                'currency' => 'IDR',
                'locale' => 'en',
                'sizes' => ['top' => 'M', 'bottom' => 'M', 'shoes' => '38'],
                'notifications_enabled' => true,
            ],
        );

        Wear::where('user_id', $user->id)->delete();
        WishlistItem::where('user_id', $user->id)->delete();
        InsightSnapshot::where('user_id', $user->id)->delete();
        $this->deleteLooks($user);
        Item::where('user_id', $user->id)->forceDelete();

        $categories = Category::all()->keyBy('slug');
        $items = $this->seedItems($user, $categories);
        $this->seedWears($user, $items);
        $this->seedLooks($user, $items);
        $this->seedWishlist($user, $categories);
        $this->seedInsight($user);
    }

    /**
     * @param  Collection<string, Category>  $categories
     * @return Collection<int, Item>
     */
    private function seedItems(User $user, $categories): Collection
    {
        $definitions = [
            // Bags (5) — sengaja di depan supaya tidak kena needs_wash.
            ['bags', 'Everyday Tote', 'Tan', '#B98C63', 489000],
            ['bags', 'Leather Shoulder Bag', 'Chocolate', '#4E3428', 679000],
            ['bags', 'Canvas Market Tote', 'Cream', '#F2E8D5', 219000],
            ['bags', 'Mini Crossbody', 'Black', '#211C29', 359000],
            ['bags', 'Woven Straw Bag', 'Natural', '#E3D3BC', 279000],
            // Tops (12)
            ['tops', 'Ivory Silk Blouse', 'Ivory', '#EFE6DA', 312000],
            ['tops', 'Rose Satin Shirt', 'Rose', '#C98F86', 259000],
            ['tops', 'White Cotton Tee', 'White', '#F4F1EC', 89000],
            ['tops', 'Sage Linen Shirt', 'Sage', '#A8B49A', 249000],
            ['tops', 'Black Ribbed Top', 'Black', '#2E2A28', 129000],
            ['tops', 'Cream Knit Sweater', 'Cream', '#E8DCC8', 379000],
            ['tops', 'Striped Long Sleeve', 'Navy', '#4A5468', 199000],
            ['tops', 'Blush Camisole', 'Blush', '#E7C3BC', 149000],
            ['tops', 'Olive Utility Shirt', 'Olive', '#7C7A55', 279000],
            ['tops', 'Grey Hoodie', 'Grey', '#9A9A96', 329000],
            ['tops', 'Terracotta Blouse', 'Terracotta', '#B4694E', 239000],
            ['tops', 'Navy Polo', 'Navy', '#4A5468', 189000],
            // Bottoms (10)
            ['bottoms', 'Rose Wide-Leg', 'Rose', '#C98F86', 489000],
            ['bottoms', 'Ivory Tailored Trousers', 'Ivory', '#EFE6DA', 399000],
            ['bottoms', 'Black Straight Jeans', 'Black', '#2E2A28', 429000],
            ['bottoms', 'Blue Denim Jeans', 'Indigo', '#5A6B85', 379000],
            ['bottoms', 'Beige Chinos', 'Beige', '#D6C3A8', 299000],
            ['bottoms', 'Grey Pleated Skirt', 'Grey', '#9A9A96', 269000],
            ['bottoms', 'Chocolate Wide-Leg', 'Chocolate', '#4E3428', 459000],
            ['bottoms', 'Olive Cargo Pants', 'Olive', '#7C7A55', 349000],
            ['bottoms', 'White Linen Shorts', 'White', '#F4F1EC', 199000],
            ['bottoms', 'Navy Midi Skirt', 'Navy', '#4A5468', 319000],
            // Shoes (8)
            ['shoes', 'Court Sneakers', 'White', '#F4F1EC', 549000],
            ['shoes', 'Tan Loafers', 'Tan', '#B98C63', 629000],
            ['shoes', 'Black Ballet Flats', 'Black', '#2E2A28', 389000],
            ['shoes', 'White Sandals', 'White', '#F4F1EC', 259000],
            ['shoes', 'Brown Chelsea Boots', 'Brown', '#6B4A36', 799000],
            ['shoes', 'Grey Running Shoes', 'Grey', '#9A9A96', 689000],
            ['shoes', 'Cream Espadrilles', 'Cream', '#E8DCC8', 329000],
            ['shoes', 'Black Heeled Sandals', 'Black', '#2E2A28', 459000],
            // Outerwear (7)
            ['outerwear', 'Camel Wool Coat', 'Camel', '#B98C63', 1249000],
            ['outerwear', 'Black Blazer', 'Black', '#2E2A28', 899000],
            ['outerwear', 'Denim Jacket', 'Indigo', '#5A6B85', 549000],
            ['outerwear', 'Beige Trench', 'Beige', '#D6C3A8', 999000],
            ['outerwear', 'Olive Bomber', 'Olive', '#7C7A55', 679000],
            ['outerwear', 'Grey Cardigan', 'Grey', '#9A9A96', 429000],
            ['outerwear', 'Cream Knit Vest', 'Cream', '#E8DCC8', 289000],
        ];

        $created = collect();

        foreach ($definitions as $index => $definition) {
            [$slug, $name, $colorName, $colorHex, $price] = $definition;
            $category = $categories->get($slug);
            $status = $index < 28
                ? ItemStatus::Ready
                : ($index < 37 ? ItemStatus::NeedsWash : ItemStatus::InLaundry);

            $created->push(Item::create([
                'user_id' => $user->id,
                'category_id' => $category->id,
                'name' => $name,
                'price' => $price,
                'color_hex' => $colorHex,
                'color_name' => $colorName,
                'color_family' => $this->colorFamily($colorName),
                'descriptor' => 'everyday',
                'status' => $status,
                'wears_since_wash' => $status === ItemStatus::NeedsWash
                    ? ($category->wash_threshold ?? 1)
                    : 0,
                'last_worn_at' => $status === ItemStatus::InLaundry ? null : now()->subDays(($index % 20) + 1),
                'source' => ItemSource::Photo,
                'added_at' => now()->subDays(30 + ($index * 5)),
            ]));
        }

        return $created;
    }

    /**
     * @param  Collection<int, Item>  $items
     */
    private function seedWears(User $user, Collection $items): void
    {
        // 3 item terakhir sengaja tidak dipakai supaya muncul sebagai idle.
        $wornItems = $items->take($items->count() - 3)->values();
        for ($i = 0; $i < 86; $i++) {
            Wear::create([
                'user_id' => $user->id,
                'item_id' => $wornItems[$i % $wornItems->count()]->id,
                'worn_on' => now()->subDays($i % 18)->toDateString(),
                'client_event_id' => 'seed-wear-'.$i,
            ]);
        }
    }

    /**
     * @param  Collection<int, Item>  $items
     */
    private function seedLooks(User $user, Collection $items): void
    {
        $ready = $items->where('status', ItemStatus::Ready)->values();
        $scores = [96, 94, 91, 88];
        $titles = [
            'Light layers, tonal beige',
            'Soft neutrals for the afternoon',
            'Easy campus basics',
            'Quiet colour, clean lines',
        ];
        $roles = ['top', 'bottom', 'shoes', 'bag'];
        $slugs = ['tops', 'bottoms', 'shoes', 'bags'];
        $categories = Category::all()->keyBy('slug');
        $counter = 0;

        for ($set = 0; $set < 3; $set++) {
            $lookSet = LookSet::create([
                'user_id' => $user->id,
                'brief' => 'Campus · 8am–3pm',
                'mood' => 'Minimal',
                'status' => $set === 0 ? LookSetStatus::Worn : LookSetStatus::Suggested,
                'engine' => 'rule_based',
                'generated_at' => now()->subDays($set),
            ]);

            for ($position = 0; $position < 4; $position++) {
                $look = Look::create([
                    'look_set_id' => $lookSet->id,
                    'position' => $position + 1,
                    'title' => $titles[$position],
                    'context' => 'Campus · 8am–3pm · 28°C humid',
                    'match_score' => $scores[$position],
                    'reasons' => [
                        'Breathable cotton for a humid 28°C',
                        'Beige, rose and tan stay in one tonal family',
                        'Sneakers — campus days average 6k steps',
                    ],
                ]);

                foreach ($slugs as $roleIndex => $slug) {
                    $candidates = $ready->filter(
                        fn (Item $item): bool => $item->category_id === $categories->get($slug)->id,
                    )->values();
                    $item = $candidates[($counter + $roleIndex) % $candidates->count()];
                    \DB::table('look_items')->insert([
                        'look_id' => $look->id,
                        'item_id' => $item->id,
                        'role' => $roles[$roleIndex],
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }

                $counter++;
            }
        }
    }

    /**
     * @param  Collection<string, Category>  $categories
     */
    private function seedWishlist(User $user, Collection $categories): void
    {
        $saves = [
            [
                'name' => 'Tan Leather Tote',
                'slug' => 'bags',
                'price' => 1249000,
                'verdict' => WishlistVerdict::WorthIt,
                'reason' => 'Pairs with 6 pieces you own.',
                'pairing' => 6,
                'cpw' => 6000,
                'evidence' => ['closest_match' => 'Everyday Tote', 'closest_match_age_years' => 3],
            ],
            [
                'name' => 'Rose Pleated Trousers',
                'slug' => 'bottoms',
                'price' => 649000,
                'verdict' => WishlistVerdict::Skip,
                'reason' => 'Same cut you already own.',
                'pairing' => 3,
                'cpw' => 54000,
                'evidence' => ['closest_match' => 'Rose Wide-Leg', 'closest_match_worn_count' => 7],
            ],
            [
                'name' => 'Cream Linen Blazer',
                'slug' => 'outerwear',
                'price' => 549000,
                'verdict' => WishlistVerdict::Unchecked,
                'reason' => 'Not enough data yet.',
                'pairing' => 0,
                'cpw' => null,
                'evidence' => [],
            ],
        ];

        foreach ($saves as $index => $save) {
            WishlistItem::create([
                'user_id' => $user->id,
                'name' => $save['name'],
                'category_id' => $categories->get($save['slug'])->id,
                'price' => $save['price'],
                'verdict' => $save['verdict'],
                'reason_primary' => $save['reason'],
                'evidence' => $save['evidence'],
                'pairing_count' => $save['pairing'],
                'projected_cpw' => $save['cpw'],
                'checked_at' => now()->subDays(5 + $index),
            ]);
        }
    }

    private function seedInsight(User $user): void
    {
        InsightSnapshot::updateOrCreate(
            ['user_id' => $user->id, 'month' => now()->format('Y-m')],
            [
                'payload' => [
                    'looks_worn' => 18,
                    'wears_logged' => 86,
                    'total_items' => 42,
                    'saves' => 3,
                ],
                'computed_at' => now(),
            ],
        );
    }

    private function deleteLooks(User $user): void
    {
        $lookIds = LookSet::where('user_id', $user->id)->pluck('id');
        $looks = Look::whereIn('look_set_id', $lookIds)->pluck('id');
        \DB::table('look_items')->whereIn('look_id', $looks)->delete();
        Look::whereIn('look_set_id', $lookIds)->delete();
        LookSet::where('user_id', $user->id)->delete();
    }

    private function colorFamily(string $colorName): string
    {
        return match ($colorName) {
            'Ivory', 'Cream', 'White', 'Sand', 'Beige', 'Natural' => 'neutral',
            'Tan', 'Camel', 'Brown', 'Chocolate' => 'warm',
            'Rose', 'Blush', 'Terracotta' => 'rose',
            'Black', 'Grey', 'Charcoal' => 'dark',
            default => 'cool',
        };
    }
}
