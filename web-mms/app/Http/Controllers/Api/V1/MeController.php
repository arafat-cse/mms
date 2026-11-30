<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\ChangePasswordRequest;
use App\Http\Resources\V1\FamilyResource;
use App\Http\Resources\V1\UserResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use App\Support\ApiToken;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Who am I, change my name, change my password.
 */
class MeController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'user' => (new UserResource($user))->resolve($request),
            'family' => (new FamilyResource($user->family))->for($user)->resolve($request),
        ]);
    }

    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
        ], [
            'name.required' => 'Please type your name.',
        ]);

        $request->user()->update(['name' => trim($data['name'])]);

        return response()->json(['user' => (new UserResource($request->user()))->resolve($request)]);
    }

    /**
     * Same rules as the website. The app that changed it stays logged in; every other token of this user is removed.
     */
    public function password(ChangePasswordRequest $request): Response
    {
        $user = $request->user();

        $user->forceFill([
            'password' => $request->input('password'),
            'must_change_password' => false,
        ])->save();

        $current = $user->currentAccessToken();
        $user->tokens()->when($current !== null, fn ($query) => $query->where('id', '!=', $current->id))->delete();

        if ($current instanceof PersonalAccessToken) {
            ApiToken::refresh($current, $user);
        }

        return response()->noContent();
    }
}
