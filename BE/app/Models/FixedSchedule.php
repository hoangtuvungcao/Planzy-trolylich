<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FixedSchedule extends Model
{
    protected $fillable = [
        'user_id',
        'category_id',
        'day_of_week',
        'start_time_minutes',
        'end_time_minutes',
        'location',
        'description',
        'remind_minutes_before',
        'recurrence_rule',
        'meta_data',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }
}
