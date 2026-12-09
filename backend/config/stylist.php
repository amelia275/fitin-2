<?php

return [

    /*
    |--------------------------------------------------------------------------
    | AI Stylist engine
    |--------------------------------------------------------------------------
    |
    | Mode default tetap rule-based (deterministik, gratis, bisa diuji).
    | LLM dipakai hanya bila diaktifkan dan kredensial tersedia; kegagalan
    | jaringan atau respons invalid jatuh kembali ke rule-based.
    |
    */

    'llm' => [
        'enabled' => env('STYLIST_LLM_ENABLED', false),
        'provider' => env('STYLIST_LLM_PROVIDER', 'gemini'),
        'gemini' => [
            'key' => env('GEMINI_API_KEY'),
            'model' => env('GEMINI_MODEL', 'gemini-3.5-flash-lite'),
        ],
    ],

];
