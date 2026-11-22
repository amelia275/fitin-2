<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('items', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('category_id')->constrained()->restrictOnDelete();
            $table->string('name');
            $table->string('brand')->nullable();
            $table->bigInteger('price')->nullable();
            $table->string('color_hex', 9)->nullable();
            $table->string('color_name')->nullable();
            $table->string('color_family')->nullable();
            $table->string('descriptor')->nullable();
            $table->string('status')->default('ready');
            $table->unsignedInteger('wears_since_wash')->default(0);
            $table->timestamp('last_worn_at')->nullable();
            $table->string('photo_path')->nullable();
            $table->string('photo_thumb_path')->nullable();
            $table->string('source')->default('photo');
            $table->timestamp('added_at');
            $table->unsignedBigInteger('wishlist_item_id')->nullable();
            $table->softDeletes();
            $table->timestamps();

            $table->index(['user_id', 'status']);
            $table->index(['user_id', 'category_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('items');
    }
};
