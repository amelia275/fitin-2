<?php

namespace App;

enum LookSetStatus: string
{
    case Suggested = 'suggested';
    case Worn = 'worn';
    case Rejected = 'rejected';
}
