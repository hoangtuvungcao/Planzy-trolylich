<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Support\ApiTransformer;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class EventController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $payload = $request->validate([
            'start' => ['required', 'date'],
            'end' => ['required', 'date', 'after_or_equal:start'],
        ]);

        $events = $request->user()
            ->scheduleEvents()
            ->where('start_epoch', '<=', $payload['end'])
            ->where('end_epoch', '>=', $payload['start'])
            ->orderBy('start_epoch')
            ->get();

        return response()->json([
            'data' => $events->map(fn ($event) => ApiTransformer::event($event))->values(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $payload = $this->validatePayload($request);

        $event = $request->user()->scheduleEvents()->create([
            'category_id' => $payload['categoryId'],
            'title' => $payload['title'],
            'start_epoch' => $payload['startEpoch'],
            'end_epoch' => $payload['endEpoch'],
            'event_type' => $payload['eventType'],
            'is_done' => (bool) ($payload['isDone'] ?? false),
            'is_override' => (bool) ($payload['isOverride'] ?? false),
            'location' => $payload['location'] ?? null,
            'description' => $payload['description'] ?? null,
            'remind_minutes_before' => $payload['remindMinutesBefore'] ?? 0,
            'recurrence_rule' => $payload['recurrenceRule'] ?? null,
            'meta_data' => $payload['metaData'] ?? null,
        ]);

        return response()->json([
            'data' => ApiTransformer::event($event),
        ], 201);
    }

    public function update(Request $request, int $event): JsonResponse
    {
        $payload = $this->validatePayload($request);
        $target = $request->user()->scheduleEvents()->findOrFail($event);

        $target->update([
            'category_id' => $payload['categoryId'],
            'title' => $payload['title'],
            'start_epoch' => $payload['startEpoch'],
            'end_epoch' => $payload['endEpoch'],
            'event_type' => $payload['eventType'],
            'is_done' => (bool) ($payload['isDone'] ?? false),
            'is_override' => (bool) ($payload['isOverride'] ?? false),
            'location' => $payload['location'] ?? null,
            'description' => $payload['description'] ?? null,
            'remind_minutes_before' => $payload['remindMinutesBefore'] ?? 0,
            'recurrence_rule' => $payload['recurrenceRule'] ?? null,
            'meta_data' => $payload['metaData'] ?? null,
        ]);

        return response()->json([
            'data' => ApiTransformer::event($target->fresh()),
        ]);
    }

    public function destroy(Request $request, int $event): JsonResponse
    {
        $request->user()->scheduleEvents()->findOrFail($event)->delete();

        return response()->json([
            'message' => 'Đã xóa sự kiện.',
        ]);
    }

    public function toggleComplete(Request $request, int $event): JsonResponse
    {
        $payload = $request->validate([
            'isDone' => ['required', 'boolean'],
        ]);

        $target = $request->user()->scheduleEvents()->findOrFail($event);
        $target->update(['is_done' => $payload['isDone']]);

        return response()->json([
            'data' => ApiTransformer::event($target->fresh()),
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
            'title' => ['required', 'string', 'max:255'],
            'startEpoch' => ['required', 'date'],
            'endEpoch' => ['required', 'date', 'after:startEpoch'],
            'eventType' => ['required', 'string', 'max:100'],
            'isDone' => ['nullable', 'boolean'],
            'isOverride' => ['nullable', 'boolean'],
            'location' => ['nullable', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'remindMinutesBefore' => ['nullable', 'integer', 'min:0'],
            'recurrenceRule' => ['nullable', 'string', 'max:100'],
            'metaData' => ['nullable', 'string'],
        ]);
    }
}
