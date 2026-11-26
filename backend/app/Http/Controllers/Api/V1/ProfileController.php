<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateProfileRequest;
use App\Http\Resources\ProfileResource;
use App\Services\AppCacheService;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function show(Request $request): ProfileResource
    {
        return ProfileResource::make($request->user());
    }

    public function update(UpdateProfileRequest $request): ProfileResource
    {
        $request->user()->update($request->validated());
        app(AppCacheService::class)->forgetUser($request->user()->id);

        return ProfileResource::make($request->user()->refresh());
    }
}
