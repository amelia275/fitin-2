<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('look_sets', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('brief');
            $table->string('mood')->nullable();
            $table->text('note')->nullable();
            $table->decimal('weather_temp', 5, 1)->nullable();
            $table->string('weather_desc')->nullable();
            $table->string('status')->default('suggested');
            $table->string('engine')->default('rule_based');
            $table->timestamp('generated_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('look_sets');
    }
};
