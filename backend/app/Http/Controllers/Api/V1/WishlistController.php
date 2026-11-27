<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CheckWishlistRequest;
use App\Http\Requests\Api\V1\PhotoFromUrlRequest;
use App\Http\Requests\Api\V1\PreviewLinkRequest;
use App\Http\Requests\Api\V1\StoreWishlistRequest;
use App\Http\Requests\Api\V1\UploadWishlistPhotoRequest;
use App\Http\Resources\ItemResource;
use App\Http\Resources\WishlistItemResource;
use App\ItemSource;
use App\ItemStatus;
use App\Jobs\ComputeMonthlyInsights;
use App\Models\Category;
use App\Models\Item;
use App\Models\WishlistItem;
use App\Services\AppCacheService;
use App\Services\LinkPreviewService;
use App\Services\WishlistChecker;
use App\WishlistVerdict;
use Illuminate\Foundation\Auth\Access\AuthorizesRequests;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\Storage;

class WishlistController extends Controller
{
    use AuthorizesRequests;

    public function index(Request $request): AnonymousResourceCollection
    {
        $query = WishlistItem::where('user_id', $request->user()->id);

        if ($request->filled('verdict')) {
            $query->where('verdict', $request->string('verdict')->toString());
        }

        $perPage = min(100, max(1, $request->integer('per_page', 20)));

        return WishlistItemResource::collection(
            $query->orderByDesc('created_at')->paginate($perPage),
        );
    }

    public function check(
        CheckWishlistRequest $request,
        WishlistChecker $checker,
    ): JsonResponse {
        $result = $checker->check(
            $request->validated(),
            Item::where('user_id', $request->user()->id)->with('category')->get(),
        );

        return response()->json(['data' => $result]);
    }

    public function previewLink(
        PreviewLinkRequest $request,
        LinkPreviewService $preview,
    ): JsonResponse {
        return response()->json([
            'data' => $preview->fetch($request->string('url')->toString()),
        ]);
    }

    public function uploadPhoto(
        UploadWishlistPhotoRequest $request,
        WishlistItem $item,
    ): JsonResponse {
        $this->authorize('update', $item);

        $path = $request->file('photo')->store(
            'wishlist/'.$request->user()->id,
            'local',
        );
        $item->update(['photo_path' => $path]);
        app(AppCacheService::class)->forgetUser($request->user()->id);

        return WishlistItemResource::make($item->load('category'))
            ->response()
            ->setStatusCode(201);
    }

    public function photoFromUrl(
        PhotoFromUrlRequest $request,
        WishlistItem $item,
        LinkPreviewService $preview,
    ): JsonResponse {
        $this->authorize('update', $item);

        $bytes = $preview->fetchImage($request->string('url')->toString());
        if ($bytes === null) {
            return response()->json(['message' => 'Gambar tidak bisa diunduh'], 422);
        }

        $path = 'wishlist/'.$request->user()->id.'/'.md5(uniqid('', true)).'.jpg';
        Storage::disk('local')->put($path, $bytes);
        $item->update(['photo_path' => $path]);
        app(AppCacheService::class)->forgetUser($request->user()->id);

        return WishlistItemResource::make($item->load('category'))
            ->response()
            ->setStatusCode(201);
    }

    public function store(StoreWishlistRequest $request): JsonResponse
    {
        $this->authorize('create', WishlistItem::class);

        $save = WishlistItem::create([
            'user_id' => $request->user()->id,
            'category_id' => $request->filled('category')
                ? Category::where('slug', $request->string('category')->toString())->value('id')
                : $request->integer('category_id'),
            'name' => $request->string('name')->toString(),
            'price' => $request->input('price'),
            'url' => $request->input('url'),
            'color_name' => $request->input('color_name'),
            'verdict' => $request->input('verdict', WishlistVerdict::Unchecked->value),
            'checked_at' => $request->has('verdict') ? now() : null,
        ]);
        app(AppCacheService::class)->forgetUser($request->user()->id);

        return WishlistItemResource::make($save->load('category'))
            ->response()
            ->setStatusCode(201);
    }

    public function show(WishlistItem $item): WishlistItemResource
    {
        $this->authorize('view', $item);

        return WishlistItemResource::make($item->load('category'));
    }

    public function update(Request $request, WishlistItem $item): WishlistItemResource
    {
        $this->authorize('update', $item);
        $data = $request->validate([
            'kept_anyway' => ['sometimes', 'boolean'],
            'verdict' => ['sometimes', 'in:worth_it,unchecked,skip'],
        ]);
        $item->update($data);
        app(AppCacheService::class)->forgetUser($item->user_id);

        return WishlistItemResource::make($item->load('category'));
    }

    public function destroy(WishlistItem $item): JsonResponse
    {
        $this->authorize('delete', $item);
        $userId = $item->user_id;
        $item->delete();
        app(AppCacheService::class)->forgetUser($userId);

        return response()->json(['message' => 'Save removed']);
    }

    public function buy(WishlistItem $item): JsonResponse
    {
        $this->authorize('buy', $item);

        $newItem = Item::create([
            'user_id' => $item->user_id,
            'category_id' => $item->category_id,
            'name' => $item->name,
            'brand' => $item->brand,
            'price' => $item->price,
            'color_hex' => $item->color_hex,
            'color_name' => $item->color_name,
            'photo_path' => $item->photo_path,
            'status' => ItemStatus::Ready,
            'source' => ItemSource::Purchase,
            'wishlist_item_id' => $item->id,
            'added_at' => now(),
        ]);

        $item->update(['purchased_at' => now(), 'item_id' => $newItem->id]);
        app(AppCacheService::class)->forgetUser($item->user_id);
        ComputeMonthlyInsights::dispatch($item->user_id, now()->format('Y-m'));

        return response()->json([
            'item' => ItemResource::make($newItem->load('category'))->resolve(),
            'summary' => [
                'items' => Item::where('user_id', $item->user_id)->count(),
                'saves' => WishlistItem::where('user_id', $item->user_id)
                    ->whereNull('purchased_at')
                    ->count(),
            ],
        ], 201);
    }
}
