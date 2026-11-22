<?php

namespace App;

enum ItemSource: string
{
    case Photo = 'photo';
    case Link = 'link';
    case Purchase = 'purchase';
}
