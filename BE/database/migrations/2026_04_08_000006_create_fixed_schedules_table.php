<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fixed_schedules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('category_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('day_of_week');
            $table->unsignedSmallInteger('start_time_minutes');
            $table->unsignedSmallInteger('end_time_minutes');
            $table->string('location')->nullable();
            $table->text('description')->nullable();
            $table->unsignedInteger('remind_minutes_before')->default(0);
            $table->string('recurrence_rule')->nullable();
            $table->text('meta_data')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'day_of_week']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fixed_schedules');
    }
};
