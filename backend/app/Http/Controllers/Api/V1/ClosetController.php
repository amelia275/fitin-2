<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\LogWearRequest;
use App\Http\Requests\Api\V1\StoreItemRequest;
use App\Http\Requests\Api\V1\UpdateItemRequest;
use App\Http\Requests\Api\V1\UploadPhotoRequest;
use App\Http\Resources\ItemResource;
use App\ItemSource;
use App\ItemStatus;
use App\Jobs\ComputeMonthlyInsights;
use App\Jobs\ProcessItemPhoto;
use App\Jobs\SendWashReminder;
use App\Models\Category;
use App\Models\Item;
use App\Models\ItemPhoto;
use App\Models\Wear;
use App\Services\AppCacheService;
use App\Services\ColorNamer;
use App\Services\WashStatusService;
use Illuminate\Foundation\Auth\Access\AuthorizesRequests;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Str;

class ClosetController extends Controller
{
    use AuthorizesRequests;

    public function index(Request $request): AnonymousResourceCollection
    {
        $query = Item::where('user_id', $request->user()->id)
            ->with('category');

        if ($request->filled('category')) {
            $query->whereHas('category', fn ($builder) => $builder->where('slug', $request->string('category')->toString()));
        }
        if ($request->filled('status')) {
            $query->where('status', $request->string('status')->toString());
        }
        if ($request->filled('search')) {
            $query->where('name', 'like', '%'.$request->string('search')->toString().'%');
        }

        $perPage = min(100, max(1, $request->integer('per_page', 20)));

        return ItemResource::collection(
            $query->orderByDesc('added_at')->paginate($perPage),
        );
    }

    public function wears(Request $request): JsonResponse
    {
        $logs = Wear::where('user_id', $request->user()->id)
            ->orderByDesc('worn_on')
            ->limit(500)
            ->get()
            ->map(fn (Wear $log) => [
                'id' => $log->id,
                'itemId' => $log->item_id,
                'wornAt' => $log->worn_on?->toISOString(),
                'occasion' => 'campus',
                'companionItemIds' => [],
                'note' => $log->note,
            ]);

        return response()->json(['data' => $logs]);
    }

    public function summary(Request $request, AppCacheService $cache): JsonResponse
    {
        $userId = $request->user()->id;
        $payload = $cache->remember(
            $cache->summaryKey($userId),
            function () use ($userId): array {
                $items = Item::where('user_id', $userId)->get();

                return [
                    'total' => $items->count(),
                    'ready' => $items->where('status', ItemStatus::Ready)->count(),
                    'needs_wash' => $items->where('status', ItemStatus::NeedsWash)->count(),
                    'in_laundry' => $items->where('status', ItemStatus::InLaundry)->count(),
                ];
            },
        );

        return response()->json($payload);
    }

    public function store(StoreItemRequest $request): JsonResponse
    {
        $this->authorize('create', Item::class);

        $hex = $request->string('color_hex')->toString();
        $colorName = $request->string('color_name')->toString();
        if ($hex !== '' && $colorName === '') {
            $colorName = app(ColorNamer::class)->name($hex);
        }

        $item = Item::create([
            'user_id' => $request->user()->id,
            'category_id' => $request->filled('category')
                ? Category::where('slug', $request->string('category')->toString())->value('id')
                : $request->integer('category_id'),
            'name' => $request->string('name')->toString(),
            'brand' => $request->input('brand'),
            'price' => $request->input('price'),
            'color_hex' => $hex === '' ? null : $hex,
            'color_name' => $colorName === '' ? null : $colorName,
            'status' => $request->input('status', ItemStatus::Ready->value),
            'source' => ItemSource::Photo,
            'added_at' => now(),
        ]);
        app(AppCacheService::class)->forgetUser($request->user()->id);

        return ItemResource::make($item->load('category'))
            ->response()
            ->setStatusCode(201);
    }

    public function show(Item $item): ItemResource
    {
        $this->authorize('view', $item);

        return ItemResource::make($item->load('category'));
    }

    public function update(UpdateItemRequest $request, Item $item): ItemResource
    {
        $this->authorize('update', $item);
        $data = $request->validated();
        if ($request->filled('category')) {
            $data['category_id'] = Category::where('slug', $request->string('category')->toString())->value('id');
            unset($data['category']);
        }
        $item->update($data);
        app(AppCacheService::class)->forgetUser($item->user_id);

        return ItemResource::make($item->load('category'));
    }

    public function destroy(Item $item): JsonResponse
    {
        $this->authorize('delete', $item);
        Wear::where('item_id', $item->id)->delete();
        $userId = $item->user_id;
        $item->delete();
        app(AppCacheService::class)->forgetUser($userId);

        return response()->json(['message' => 'Item removed']);
    }

    public function wear(
        LogWearRequest $request,
        Item $item,
        WashStatusService $washStatus,
    ): ItemResource {
        $this->authorize('wear', $item);

        Wear::create([
            'user_id' => $request->user()->id,
            'item_id' => $item->id,
            'worn_on' => $request->input('worn_on', now()->toDateString()),
            'note' => $request->input('note'),
            'client_event_id' => $request->string('client_event_id')->toString() ?: Str::uuid()->toString(),
        ]);
        $washStatus->afterWear($item);
        if ($item->status === ItemStatus::NeedsWash) {
            SendWashReminder::dispatch($request->user()->id, $item->name);
        }
        app(AppCacheService::class)->forgetUser($request->user()->id);
        ComputeMonthlyInsights::dispatch($request->user()->id, now()->format('Y-m'));

        return ItemResource::make($item->load('category'));
    }

    public function wash(Item $item, WashStatusService $washStatus): ItemResource
    {
        $this->authorize('wash', $item);
        $washStatus->markWashed($item);
        app(AppCacheService::class)->forgetUser($item->user_id);

        return ItemResource::make($item->load('category'));
    }

    public function uploadPhoto(UploadPhotoRequest $request, Item $item): JsonResponse
    {
        $this->authorize('uploadPhoto', $item);

        $path = $request->file('photo')->store(
            'photos/'.$request->user()->id,
            'local',
        );
        ItemPhoto::create([
            'item_id' => $item->id,
            'path' => $path,
            'is_primary' => true,
        ]);
        $item->update(['photo_path' => $path, 'photo_thumb_path' => $path]);
        app(AppCacheService::class)->forgetUser($request->user()->id);
        ProcessItemPhoto::dispatch($item->id, $path, $request->string('color_hex')->toString() ?: null);

        return ItemResource::make($item->load('category'))
            ->response()
            ->setStatusCode(201);
    }
}
