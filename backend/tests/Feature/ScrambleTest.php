<?php

namespace Tests\Feature;

use Tests\TestCase;

class ScrambleTest extends TestCase
{
    public function test_dokumen_openapi_tergenerate(): void
    {
        $this->app->instance('env', 'local');

        $response = $this->getJson('/docs/api.json');

        $response->assertOk()
            ->assertJsonPath('openapi', '3.1.2')
            ->assertJsonPath('info.title', 'FitIn API');
    }
}
