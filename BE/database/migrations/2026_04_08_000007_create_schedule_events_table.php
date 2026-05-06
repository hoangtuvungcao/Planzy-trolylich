<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('schedule_events', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('category_id')->constrained()->cascadeOnDelete();
            $table->string('title');
            $table->dateTime('start_epoch');
            $table->dateTime('end_epoch');
            $table->string('event_type');
            $table->boolean('is_done')->default(false);
            $table->boolean('is_override')->default(false);
            $table->string('location')->nullable();
            $table->text('description')->nullable();
            $table->unsignedInteger('remind_minutes_before')->default(0);
            $table->string('recurrence_rule')->nullable();
            $table->text('meta_data')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'start_epoch', 'end_epoch']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('schedule_events');
    }
};
