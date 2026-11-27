<?php

namespace App\Services\Push;

use App\Models\PushToken;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use Throwable;

/**
 * Firebase Cloud Messaging, HTTP v1 API, with a Google service account (JSON key file).
 * No extra package: the OAuth token is made with a signed JWT (RS256, openssl) and kept ~50 minutes.
 */
class FcmPushSender implements PushSender
{
    private const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

    private const DEAD_TOKEN_CODES = ['UNREGISTERED', 'INVALID_ARGUMENT', 'NOT_FOUND'];

    /**
     * @var array<string, mixed>|null
     */
    private ?array $credentials = null;

    public function __construct(
        private readonly ?string $credentialsPath,
        private readonly ?string $projectId = null,
    ) {
    }

    public function send(PushToken $token, PushMessage $message): bool
    {
        try {
            $credentials = $this->credentials();
            $project = $this->projectId ?: (string) ($credentials['project_id'] ?? '');
            if ($project === '') {
                throw new RuntimeException('No Firebase project id (FCM_PROJECT_ID or project_id in the key file).');
            }

            $response = $this->post($credentials, $project, $token, $message);

            // The cached access token may have been revoked: try once with a fresh one.
            if ($response->status() === 401) {
                Cache::forget($this->cacheKey($credentials));
                $response = $this->post($credentials, $project, $token, $message);
            }
        } catch (Throwable $exception) {
            Log::warning('Push alert not sent (FCM setup or network problem)', ['error' => $exception->getMessage()]);

            return false;
        }

        if ($response->successful()) {
            $token->forceFill(['last_used_at' => now()])->save();

            return true;
        }

        if ($this->isDeadToken($response)) {
            // The app was removed or the phone token changed: stop sending to it.
            $token->delete();

            return false;
        }

        Log::warning('Push alert not sent (FCM error)', ['status' => $response->status(), 'body' => $response->json()]);

        return false;
    }

    /**
     * @param  array<string, mixed>  $credentials
     */
    private function post(array $credentials, string $project, PushToken $token, PushMessage $message): Response
    {
        return Http::withToken($this->accessToken($credentials))
            ->acceptJson()
            ->timeout(15)
            ->post("https://fcm.googleapis.com/v1/projects/{$project}/messages:send", [
                'message' => $message->toFcm($token->token),
            ]);
    }

    private function isDeadToken(Response $response): bool
    {
        if ($response->status() === 404) {
            return true;
        }

        $error = (array) $response->json('error', []);
        if (in_array($error['status'] ?? null, self::DEAD_TOKEN_CODES, true)) {
            return true;
        }

        foreach ((array) ($error['details'] ?? []) as $detail) {
            if (in_array($detail['errorCode'] ?? null, self::DEAD_TOKEN_CODES, true)) {
                return true;
            }
        }

        return false;
    }

    /**
     * @param  array<string, mixed>  $credentials
     */
    private function accessToken(array $credentials): string
    {
        return Cache::remember($this->cacheKey($credentials), now()->addMinutes(50), function () use ($credentials) {
            $tokenUri = (string) ($credentials['token_uri'] ?? 'https://oauth2.googleapis.com/token');

            $token = Http::asForm()->timeout(15)->post($tokenUri, [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $this->jwt($credentials, $tokenUri),
            ])->throw()->json('access_token');

            if (! is_string($token) || $token === '') {
                throw new RuntimeException('Google did not return an access token.');
            }

            return $token;
        });
    }

    /**
     * @param  array<string, mixed>  $credentials
     */
    private function jwt(array $credentials, string $audience): string
    {
        $now = time();
        $header = ['alg' => 'RS256', 'typ' => 'JWT'];
        $claims = [
            'iss' => $credentials['client_email'],
            'scope' => self::SCOPE,
            'aud' => $audience,
            'iat' => $now,
            'exp' => $now + 3600,
        ];

        $unsigned = self::base64url((string) json_encode($header)).'.'.self::base64url((string) json_encode($claims));

        $key = openssl_pkey_get_private((string) $credentials['private_key']);
        if ($key === false || ! openssl_sign($unsigned, $signature, $key, OPENSSL_ALGO_SHA256)) {
            throw new RuntimeException('The Firebase private key could not be used.');
        }

        return $unsigned.'.'.self::base64url($signature);
    }

    /**
     * @return array<string, mixed>
     */
    private function credentials(): array
    {
        if ($this->credentials !== null) {
            return $this->credentials;
        }

        $path = (string) $this->credentialsPath;
        if ($path === '' || ! is_file($path)) {
            throw new RuntimeException('FCM_CREDENTIALS does not point to the service account JSON file.');
        }

        $data = json_decode((string) file_get_contents($path), true);
        if (! is_array($data) || empty($data['client_email']) || empty($data['private_key'])) {
            throw new RuntimeException('The service account JSON file is not valid.');
        }

        return $this->credentials = $data;
    }

    /**
     * @param  array<string, mixed>  $credentials
     */
    private function cacheKey(array $credentials): string
    {
        return 'smartmms.fcm.access_token.'.md5((string) $credentials['client_email']);
    }

    private static function base64url(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }
}
