<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Support\ApiTransformer;
use App\Support\DefaultScheduleSeeder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SemesterController extends Controller
{
    public function __construct(
        private readonly DefaultScheduleSeeder $defaultScheduleSeeder,
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        $semesters = $request->user()
            ->semesters()
            ->orderByDesc('is_active')
            ->orderBy('start_date')
            ->get();

        return response()->json([
            'data' => $semesters->map(fn ($semester) => ApiTransformer::semester($semester))->values(),
        ]);
    }

    public function active(Request $request): JsonResponse
    {
        $semester = $request->user()
            ->semesters()
            ->where('is_active', true)
            ->first();

        return response()->json([
            'data' => $semester ? ApiTransformer::semester($semester) : null,
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $payload = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'startDate' => ['required', 'date'],
            'endDate' => ['required', 'date', 'after_or_equal:startDate'],
            'isActive' => ['nullable', 'boolean'],
        ]);

        $user = $request->user();

        if (($payload['isActive'] ?? false) === true) {
            $user->semesters()->update(['is_active' => false]);
        }

        $semester = $user->semesters()->create([
            'name' => $payload['name'],
            'start_date' => $payload['startDate'],
            'end_date' => $payload['endDate'],
            'is_active' => (bool) ($payload['isActive'] ?? false),
        ]);

        $this->defaultScheduleSeeder->seedCategoriesForSemester($semester);

        return response()->json([
            'data' => ApiTransformer::semester($semester),
        ], 201);
    }

    public function activate(Request $request, int $semester): JsonResponse
    {
        $target = $request->user()->semesters()->findOrFail($semester);

        $request->user()->semesters()->update(['is_active' => false]);
        $target->update(['is_active' => true]);

        return response()->json([
            'data' => ApiTransformer::semester($target->fresh()),
        ]);
    }
}
