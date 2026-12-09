<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        // Test harus deterministik terlepas dari isi .env lokal. Jalur LLM
        // diuji eksplisit di StylistLlmTest dengan Http::fake.
        config(['stylist.llm.enabled' => false]);
    }
}
