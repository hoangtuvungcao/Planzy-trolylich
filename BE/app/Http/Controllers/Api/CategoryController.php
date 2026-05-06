<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Support\ApiTransformer;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CategoryController extends Controller
{
    public function indexBySemester(Request $request, int $semester): JsonResponse
    {
        $categories = $request->user()
            ->categories()
            ->where('semester_id', $semester)
            ->orderBy('id')
            ->get();

        return response()->json([
            'data' => $categories->map(fn ($category) => ApiTransformer::category($category))->values(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $payload = $request->validate([
            'semesterId' => [
                'required',
                'integer',
                Rule::exists('semesters', 'id')->where(
                    fn ($query) => $query->where('user_id', $request->user()->id),
                ),
            ],
            'name' => ['required', 'string', 'max:255'],
            'type' => ['required', 'string', 'max:100'],
            'color' => ['required', 'string', 'max:50'],
            'metaData' => ['nullable', 'string'],
        ]);

        $category = $request->user()->categories()->create([
            'semester_id' => $payload['semesterId'],
            'name' => $payload['name'],
            'type' => $payload['type'],
            'color' => $payload['color'],
            'meta_data' => $payload['metaData'] ?? null,
        ]);

        return response()->json([
            'data' => ApiTransformer::category($category),
        ], 201);
    }

    public function updateColor(Request $request, int $category): JsonResponse
    {
        $payload = $request->validate([
            'color' => ['required', 'string', 'max:50'],
        ]);

        $target = $request->user()->categories()->findOrFail($category);
        $target->update([
            'color' => $payload['color'],
        ]);

        return response()->json([
            'data' => ApiTransformer::category($target->fresh()),
        ]);
    }
}
