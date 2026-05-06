<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\EventController;
use App\Http\Controllers\Api\FixedScheduleController;
use App\Http\Controllers\Api\SemesterController;
use Illuminate\Support\Facades\Route;

Route::middleware('api.cors')->group(function (): void {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);

    Route::middleware('auth.api')->group(function (): void {
        Route::get('/me', [AuthController::class, 'me']);
        Route::put('/me', [AuthController::class, 'updateProfile']);
        Route::post('/logout', [AuthController::class, 'logout']);

        Route::get('/semesters', [SemesterController::class, 'index']);
        Route::get('/semesters/active', [SemesterController::class, 'active']);
        Route::post('/semesters', [SemesterController::class, 'store']);
        Route::post('/semesters/{semester}/activate', [SemesterController::class, 'activate']);
        Route::get('/semesters/{semester}/categories', [CategoryController::class, 'indexBySemester']);
        Route::get('/semesters/{semester}/fixed-schedules', [FixedScheduleController::class, 'indexBySemester']);

        Route::post('/categories', [CategoryController::class, 'store']);
        Route::patch('/categories/{category}/color', [CategoryController::class, 'updateColor']);
        Route::get('/categories/{category}/fixed-schedules', [FixedScheduleController::class, 'indexByCategory']);

        Route::get('/fixed-schedules/day/{dayOfWeek}', [FixedScheduleController::class, 'indexByDay']);
        Route::post('/fixed-schedules', [FixedScheduleController::class, 'store']);
        Route::put('/fixed-schedules/{fixedSchedule}', [FixedScheduleController::class, 'update']);
        Route::delete('/fixed-schedules/{fixedSchedule}', [FixedScheduleController::class, 'destroy']);

        Route::get('/events', [EventController::class, 'index']);
        Route::post('/events', [EventController::class, 'store']);
        Route::put('/events/{event}', [EventController::class, 'update']);
        Route::delete('/events/{event}', [EventController::class, 'destroy']);
        Route::patch('/events/{event}/complete', [EventController::class, 'toggleComplete']);
    });

    Route::options('/{any}', fn () => response()->noContent())->where('any', '.*');
});
