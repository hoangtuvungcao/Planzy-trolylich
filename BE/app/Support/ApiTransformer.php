<?php

namespace App\Support;

use App\Models\Category;
use App\Models\FixedSchedule;
use App\Models\ScheduleEvent;
use App\Models\Semester;
use App\Models\User;

class ApiTransformer
{
    public static function user(User $user): array
    {
        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
        ];
    }

    public static function semester(Semester $semester): array
    {
        return [
            'id' => $semester->id,
            'name' => $semester->name,
            'startDate' => $semester->start_date?->toIso8601String(),
            'endDate' => $semester->end_date?->toIso8601String(),
            'isActive' => (bool) $semester->is_active,
        ];
    }

    public static function category(Category $category): array
    {
        return [
            'id' => $category->id,
            'semesterId' => $category->semester_id,
            'name' => $category->name,
            'type' => $category->type,
            'color' => $category->color,
            'metaData' => $category->meta_data,
        ];
    }

    public static function fixedSchedule(FixedSchedule $schedule): array
    {
        return [
            'id' => $schedule->id,
            'categoryId' => $schedule->category_id,
            'dayOfWeek' => $schedule->day_of_week,
            'startTimeMinutes' => $schedule->start_time_minutes,
            'endTimeMinutes' => $schedule->end_time_minutes,
            'location' => $schedule->location,
            'description' => $schedule->description,
            'remindMinutesBefore' => $schedule->remind_minutes_before,
            'recurrenceRule' => $schedule->recurrence_rule,
            'metaData' => $schedule->meta_data,
        ];
    }

    public static function event(ScheduleEvent $event): array
    {
        return [
            'id' => $event->id,
            'categoryId' => $event->category_id,
            'title' => $event->title,
            'startEpoch' => $event->start_epoch?->toIso8601String(),
            'endEpoch' => $event->end_epoch?->toIso8601String(),
            'eventType' => $event->event_type,
            'isDone' => (bool) $event->is_done,
            'isOverride' => (bool) $event->is_override,
            'location' => $event->location,
            'description' => $event->description,
            'remindMinutesBefore' => $event->remind_minutes_before,
            'recurrenceRule' => $event->recurrence_rule,
            'metaData' => $event->meta_data,
        ];
    }
}
