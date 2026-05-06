<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Support\ApiTransformer;
use App\Support\DefaultScheduleSeeder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    public function __construct(
        private readonly DefaultScheduleSeeder $defaultScheduleSeeder,
    ) {
    }

    public function register(Request $request): JsonResponse
    {
        $payload = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'confirmed', Password::min(6)],
            'deviceName' => ['nullable', 'string', 'max:255'],
        ]);

        $user = User::query()->create([
            'name' => $payload['name'],
            'email' => $payload['email'],
            'password' => $payload['password'],
        ]);

        $this->defaultScheduleSeeder->seedInitialData($user);
        $token = $this->issueToken($user, $payload['deviceName'] ?? 'flutter-app');

        return response()->json([
            'token' => $token,
            'user' => ApiTransformer::user($user),
        ], 201);
    }

    public function login(Request $request): JsonResponse
    {
        $payload = $request->validate([
            'email' => ['required', 'string', 'email'],
            'password' => ['required', 'string'],
            'deviceName' => ['nullable', 'string', 'max:255'],
        ]);

        $user = User::query()->where('email', $payload['email'])->first();

        if (! $user || ! Hash::check($payload['password'], $user->password)) {
            return response()->json([
                'message' => 'Email hoặc mật khẩu không đúng.',
            ], 401);
        }

        $this->defaultScheduleSeeder->seedInitialData($user);
        $token = $this->issueToken($user, $payload['deviceName'] ?? 'flutter-app');

        return response()->json([
            'token' => $token,
            'user' => ApiTransformer::user($user),
        ]);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json([
            'user' => ApiTransformer::user($request->user()),
        ]);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();

        $payload = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => [
                'required',
                'string',
                'email',
                'max:255',
                Rule::unique('users', 'email')->ignore($user->id),
            ],
            'currentPassword' => ['nullable', 'string'],
            'password' => ['nullable', 'confirmed', Password::min(6)],
        ]);

        if (! empty($payload['password'])) {
            if (empty($payload['currentPassword']) ||
                ! Hash::check($payload['currentPassword'], $user->password)) {
                return response()->json([
                    'message' => 'Mật khẩu hiện tại không đúng.',
                ], 422);
            }

            $user->password = $payload['password'];
        }

        $user->name = $payload['name'];
        $user->email = $payload['email'];
        $user->save();

        return response()->json([
            'user' => ApiTransformer::user($user->fresh()),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->attributes->get('api_token')?->delete();

        return response()->json([
            'message' => 'Đăng xuất thành công.',
        ]);
    }

    private function issueToken(User $user, string $deviceName): string
    {
        $plainTextToken = bin2hex(random_bytes(32));

        $user->apiTokens()->create([
            'name' => $deviceName,
            'token' => hash('sha256', $plainTextToken),
            'last_used_at' => now(),
        ]);

        return $plainTextToken;
    }
}
