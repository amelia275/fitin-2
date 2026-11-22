<?php

namespace App\Policies;

use App\Models\User;
use App\Models\WishlistItem;

class WishlistItemPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, WishlistItem $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return true;
    }

    public function update(User $user, WishlistItem $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function delete(User $user, WishlistItem $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function buy(User $user, WishlistItem $item): bool
    {
        return $item->user_id === $user->id && $item->purchased_at === null;
    }

    public function restore(User $user, WishlistItem $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function forceDelete(User $user, WishlistItem $item): bool
    {
        return $item->user_id === $user->id;
    }
}
