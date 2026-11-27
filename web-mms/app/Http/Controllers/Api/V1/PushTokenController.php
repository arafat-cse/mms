<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\PushToken;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * The app tells the website where to send push alerts (its FCM token) and in which language.
 */
class PushTokenController extends Controller
{
    public function store(Request $request): Response
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:4096'],
            'platform' => ['required', 'string', 'in:android'],
            'locale' => ['required', 'string', 'in:bn,en'],
        ], [
            'token.required' => 'The app could not get a notification token.',
        ]);

        $user = $request->user();
        $accessToken = $user->currentAccessToken();
        abort_unless($accessToken instanceof PersonalAccessToken, 403);

        // Same phone again (or the phone now used by another login): update the one row.
        PushToken::query()->updateOrCreate(
            ['token_hash' => PushToken::hashOf($data['token'])],
            [
                'user_id' => $user->id,
                'personal_access_token_id' => $accessToken->id,
                'token' => $data['token'],
                'platform' => $data['platform'],
                'locale' => $data['locale'],
                'last_used_at' => now(),
            ],
        );

        return response()->noContent();
    }

    public function destroy(Request $request): Response
    {
        $data = $request->validate(['token' => ['required', 'string', 'max:4096']], [
            'token.required' => 'The app could not get a notification token.',
        ]);

        PushToken::query()
            ->where('token_hash', PushToken::hashOf($data['token']))
            ->where('user_id', $request->user()->id)
            ->delete();

        return response()->noContent();
    }
}
