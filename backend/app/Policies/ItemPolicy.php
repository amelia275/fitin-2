<?php

namespace App\Policies;

use App\Models\Item;
use App\Models\User;

class ItemPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return true;
    }

    public function update(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function delete(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function wear(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function wash(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function uploadPhoto(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function restore(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }

    public function forceDelete(User $user, Item $item): bool
    {
        return $item->user_id === $user->id;
    }
}
