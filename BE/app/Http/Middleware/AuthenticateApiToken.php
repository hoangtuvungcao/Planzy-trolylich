<?php

namespace App\Http\Middleware;

use App\Models\ApiToken;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class AuthenticateApiToken
{
    public function handle(Request $request, Closure $next): Response
    {
        $plainTextToken = $request->bearerToken();

        if (! is_string($plainTextToken) || $plainTextToken === '') {
            return response()->json([
                'message' => 'Thiếu access token.',
            ], 401);
        }

        $hashedToken = hash('sha256', $plainTextToken);
        $apiToken = ApiToken::query()
            ->with('user')
            ->where('token', $hashedToken)
            ->first();

        if (! $apiToken?->user) {
            return response()->json([
                'message' => 'Access token không hợp lệ hoặc đã hết hạn.',
            ], 401);
        }

        $apiToken->forceFill([
            'last_used_at' => now(),
        ])->save();

        $request->attributes->set('api_token', $apiToken);
        $request->setUserResolver(fn () => $apiToken->user);

        return $next($request);
    }
}
