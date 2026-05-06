<?php

namespace Tests\Feature;

use App\Models\User;
use App\Support\DefaultScheduleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class FixedScheduleApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_create_update_and_delete_own_fixed_schedule(): void
    {
        $user = User::factory()->create([
            'email' => 'demo@example.com',
            'password' => 'secret123',
        ]);

        $semester = app(DefaultScheduleSeeder::class)->seedInitialData($user);
        $category = $user->categories()->where('type', 'study')->firstOrFail();

        $loginResponse = $this->postJson('/api/login', [
            'email' => 'demo@example.com',
            'password' => 'secret123',
            'deviceName' => 'phpunit',
        ]);

        $token = $loginResponse->json('token');

        $createResponse = $this
            ->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/fixed-schedules', [
                'categoryId' => $category->id,
                'dayOfWeek' => 3,
                'startTimeMinutes' => 18 * 60,
                'endTimeMinutes' => 20 * 60,
                'location' => 'Room A',
                'description' => 'Created from test',
                'remindMinutesBefore' => 15,
                'recurrenceRule' => 'NONE',
                'metaData' => json_encode([
                    'subjectName' => 'Lịch học buổi tối',
                    'exactDate' => '2026-04-08T00:00:00.000000Z',
                ]),
            ]);

        $createResponse
            ->assertCreated()
            ->assertJsonPath('data.categoryId', $category->id)
            ->assertJsonPath('data.recurrenceRule', 'NONE');

        $scheduleId = $createResponse->json('data.id');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson("/api/semesters/{$semester->id}/fixed-schedules")
            ->assertOk()
            ->assertJsonFragment([
                'id' => $scheduleId,
                'location' => 'Room A',
            ]);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->putJson("/api/fixed-schedules/{$scheduleId}", [
                'id' => $scheduleId,
                'categoryId' => $category->id,
                'dayOfWeek' => 3,
                'startTimeMinutes' => 19 * 60,
                'endTimeMinutes' => 21 * 60,
                'location' => 'Room B',
                'description' => 'Updated from test',
                'remindMinutesBefore' => 30,
                'recurrenceRule' => 'NONE',
                'metaData' => json_encode([
                    'subjectName' => 'Lịch học buổi tối đã sửa',
                    'exactDate' => '2026-04-08T00:00:00.000000Z',
                ]),
            ])
            ->assertOk()
            ->assertJsonPath('data.location', 'Room B')
            ->assertJsonPath('data.startTimeMinutes', 19 * 60);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->deleteJson("/api/fixed-schedules/{$scheduleId}")
            ->assertOk()
            ->assertJson([
                'message' => 'Đã xóa lịch cố định.',
            ]);

        $this->assertDatabaseMissing('fixed_schedules', [
            'id' => $scheduleId,
        ]);
    }
}
