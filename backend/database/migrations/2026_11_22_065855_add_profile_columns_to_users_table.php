<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->string('avatar_path')->nullable()->after('email');
            $table->string('city')->nullable()->after('avatar_path');
            $table->string('timezone')->default('Asia/Jakarta')->after('city');
            $table->string('currency')->default('IDR')->after('timezone');
            $table->string('locale')->default('en')->after('currency');
            $table->json('sizes')->nullable()->after('locale');
            $table->boolean('notifications_enabled')->default(true)->after('sizes');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->dropColumn([
                'avatar_path',
                'city',
                'timezone',
                'currency',
                'locale',
                'sizes',
                'notifications_enabled',
            ]);
        });
    }
};
