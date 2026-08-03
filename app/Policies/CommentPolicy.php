<?php

namespace App\Policies;

use App\Models\User;

class CommentPolicy
{
    /**
     * Create a new policy instance.
     */
    public function __construct()
    {
        //

    }

    public function create(User $user): bool
    {
        return $user->hasAnyRole(['staff', 'non_staff']);
    }
    
}
