<?php

namespace App\Support;

use App\Models\Semester;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class DefaultScheduleSeeder
{
    public function seedInitialData(User $user): Semester
    {
        $existingSemester = $user->semesters()
            ->where('is_active', true)
            ->first() ?? $user->semesters()->first();

        if ($existingSemester) {
            $this->seedCategoriesForSemester($existingSemester);

            return $existingSemester;
        }

        return DB::transaction(function () use ($user): Semester {
            $semester = $user->semesters()->create([
                'name' => 'Kỳ Hiện tại',
                'start_date' => now()->startOfDay(),
                'end_date' => now()->endOfMonth(),
                'is_active' => true,
            ]);

            $this->seedCategoriesForSemester($semester);

            return $semester;
        });
    }

    public function seedCategoriesForSemester(Semester $semester): void
    {
        $defaults = [
            [
                'name' => 'Học tập',
                'type' => 'study',
                'color' => '0xFF3D5AFE',
            ],
            [
                'name' => 'Làm việc',
                'type' => 'work',
                'color' => '0xFFFF9800',
            ],
            [
                'name' => 'Khác',
                'type' => 'other',
                'color' => '0xFFAB47BC',
            ],
        ];

        foreach ($defaults as $default) {
            $semester->categories()->firstOrCreate(
                [
                    'type' => $default['type'],
                ],
                [
                    'user_id' => $semester->user_id,
                    'name' => $default['name'],
                    'color' => $default['color'],
                    'meta_data' => null,
                ],
            );
        }
    }
}
