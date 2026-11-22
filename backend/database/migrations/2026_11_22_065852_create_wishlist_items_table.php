<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('wishlist_items', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->foreignId('category_id')->constrained()->restrictOnDelete();
            $table->string('brand')->nullable();
            $table->bigInteger('price')->nullable();
            $table->string('url')->nullable();
            $table->string('photo_path')->nullable();
            $table->string('color_hex', 9)->nullable();
            $table->string('color_name')->nullable();
            $table->string('verdict')->default('unchecked');
            $table->text('reason_primary')->nullable();
            $table->json('evidence')->nullable();
            $table->unsignedInteger('pairing_count')->default(0);
            $table->bigInteger('projected_cpw')->nullable();
            $table->boolean('kept_anyway')->default(false);
            $table->timestamp('checked_at')->nullable();
            $table->timestamp('purchased_at')->nullable();
            $table->foreignId('item_id')->nullable()->constrained()->nullOnDelete();
            $table->timestamps();

            $table->index(['user_id', 'verdict']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('wishlist_items');
    }
};
