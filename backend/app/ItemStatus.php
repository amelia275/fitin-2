<?php

namespace App;

enum ItemStatus: string
{
    case Ready = 'ready';
    case NeedsWash = 'needs_wash';
    case InLaundry = 'in_laundry';
}
