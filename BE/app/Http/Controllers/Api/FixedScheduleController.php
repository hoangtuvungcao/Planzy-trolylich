<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Support\ApiTransformer;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class FixedScheduleController extends Controller
{
    public function indexByCategory(Request $request, int $category): JsonResponse
    {
        $schedules = $request->user()
            ->fixedSchedules()
            ->where('category_id', $category)
            ->orderBy('day_of_week')
            ->orderBy('start_time_minutes')
            ->get();

        return response()->json([
            'data' => $schedules->map(fn ($schedule) => ApiTransformer::fixedSchedule($schedule))->values(),
        ]);
    }

    public function indexBySemester(Request $request, int $semester): JsonResponse
    {
        $schedules = $request->user()
            ->fixedSchedules()
            ->whereHas('category', fn ($query) => $query->where('semester_id', $semester))
            ->orderBy('day_of_week')
            ->orderBy('start_time_minutes')
            ->get();

        return response()->json([
            'data' => $schedules->map(fn ($schedule) => ApiTransformer::fixedSchedule($schedule))->values(),
        ]);
    }

    public function indexByDay(Request $request, int $dayOfWeek): JsonResponse
    {
        $schedules = $request->user()
            ->fixedSchedules()
            ->where('day_of_week', $dayOfWeek)
            ->orderBy('start_time_minutes')
            ->get();

        return response()->json([
            'data' => $schedules->map(fn ($schedule) => ApiTransformer::fixedSchedule($schedule))->values(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $payload = $this->validatePayload($request);

        $schedule = $request->user()->fixedSchedules()->create([
            'category_id' => $payload['categoryId'],
            'day_of_week' => $payload['dayOfWeek'],
            'start_time_minutes' => $payload['startTimeMinutes'],
            'end_time_minutes' => $payload['endTimeMinutes'],
            'location' => $payload['location'] ?? null,
            'description' => $payload['description'] ?? null,
            'remind_minutes_before' => $payload['remindMinutesBefore'] ?? 0,
            'recurrence_rule' => $payload['recurrenceRule'] ?? null,
            'meta_data' => $payload['metaData'] ?? null,
        ]);

        return response()->json([
            'data' => ApiTransformer::fixedSchedule($schedule),
        ], 201);
    }

    public function update(Request $request, int $fixedSchedule): JsonResponse
    {
        $payload = $this->validatePayload($request);
        $schedule = $request->user()->fixedSchedules()->findOrFail($fixedSchedule);

        $schedule->update([
            'category_id' => $payload['categoryId'],
            'day_of_week' => $payload['dayOfWeek'],
            'start_time_minutes' => $payload['startTimeMinutes'],
            'end_time_minutes' => $payload['endTimeMinutes'],
            'location' => $payload['location'] ?? null,
            'description' => $payload['description'] ?? null,
            'remind_minutes_before' => $payload['remindMinutesBefore'] ?? 0,
            'recurrence_rule' => $payload['recurrenceRule'] ?? null,
            'meta_data' => $payload['metaData'] ?? null,
        ]);

        return response()->json([
            'data' => ApiTransformer::fixedSchedule($schedule->fresh()),
        ]);
    }

    public function destroy(Request $request, int $fixedSchedule): JsonResponse
    {
        $request->user()->fixedSchedules()->findOrFail($fixedSchedule)->delete();

        return response()->json([
            'message' => 'Đã xóa lịch cố định.',
        ]);
    }

    private function validatePayload(Request $request): array
    {
        return $request->validate([
            'categoryId' => [
                'required',
                'integer',
                Rule::exists('categories', 'id')->where(
                    fn ($query) => $query->where('user_id', $request->user()->id),
                ),
            ],
            'dayOfWeek' => ['required', 'integer', 'between:1,7'],
            'startTimeMinutes' => ['required', 'integer', 'min:0', 'max:1439'],
            'endTimeMinutes' => ['required', 'integer', 'min:1', 'max:1440', 'gt:startTimeMinutes'],
            'location' => ['nullable', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'remindMinutesBefore' => ['nullable', 'integer', 'min:0'],
            'recurrenceRule' => ['nullable', 'string', 'max:100'],
            'metaData' => ['nullable', 'string'],
        ]);
    }
}
