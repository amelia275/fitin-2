<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('wears', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('item_id')->nullable()->constrained()->nullOnDelete();
            $table->unsignedBigInteger('look_id')->nullable();
            $table->date('worn_on');
            $table->text('note')->nullable();
            $table->string('client_event_id');
            $table->timestamps();

            $table->unique(['user_id', 'client_event_id']);
            $table->index(['user_id', 'worn_on']);
            $table->index(['item_id', 'worn_on']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('wears');
    }
};
