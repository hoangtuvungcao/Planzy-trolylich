<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ScheduleEvent extends Model
{
    protected $table = 'schedule_events';

    protected $fillable = [
        'user_id',
        'category_id',
        'title',
        'start_epoch',
        'end_epoch',
        'event_type',
        'is_done',
        'is_override',
        'location',
        'description',
        'remind_minutes_before',
        'recurrence_rule',
        'meta_data',
    ];

    protected function casts(): array
    {
        return [
            'start_epoch' => 'datetime',
            'end_epoch' => 'datetime',
            'is_done' => 'boolean',
            'is_override' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }
}
