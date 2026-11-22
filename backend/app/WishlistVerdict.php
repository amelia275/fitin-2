<?php

namespace App;

enum WishlistVerdict: string
{
    case WorthIt = 'worth_it';
    case Unchecked = 'unchecked';
    case Skip = 'skip';
}
