<?php

namespace Tests\Feature\Api\V1;

use App\Models\Device;
use App\Models\Family;
use App\Models\Member;
use App\Models\User;
use App\Support\ApiToken;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/**
 * Base for the mobile API tests: a family with an owner, a relative, a member with a box,
 * and a second family that must never be reachable.
 */
abstract class ApiTestCase extends TestCase
{
    use RefreshDatabase;

    protected Family $family;

    protected User $owner;

    protected User $relative;

    protected Member $member;

    protected Device $device;

    protected Family $otherFamily;

    protected User $otherOwner;

    protected Member $otherMember;

    /**
     * @var array<int, string> user id => plain token
     */
    private array $tokens = [];

    protected function setUp(): void
    {
        parent::setUp();

        // 2026-11-25 20:30 UTC = Thursday 26 Nov 02:30 in Dhaka
        Carbon::setTestNow(Carbon::parse('2026-11-25 20:30:00', 'UTC'));

        $this->family = Family::factory()->create(['name' => 'Rahman Family']);
        $this->owner = User::factory()->owner($this->family)->create(['email' => 'owner@x.test']);
        $this->relative = User::factory()->familyUser($this->family)->create(['email' => 'relative@x.test']);
        $this->member = Member::factory()->create(['family_id' => $this->family->id, 'name' => 'Rahim', 'color' => '#006699']);
        $this->device = Device::factory()->forMember($this->member)->online()->create(['slot_count' => 4, 'serial' => 'SMMS-0001']);

        $this->otherFamily = Family::factory()->create(['name' => 'Other Family']);
        $this->otherOwner = User::factory()->owner($this->otherFamily)->create(['email' => 'other@x.test']);
        $this->otherMember = Member::factory()->create(['family_id' => $this->otherFamily->id, 'name' => 'Stranger']);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();

        parent::tearDown();
    }

    protected function tokenFor(User $user): string
    {
        return $this->tokens[$user->id] ??= ApiToken::issue($user, 'test phone');
    }

    /**
     * A JSON request as this user (with a real Sanctum token, a fresh guard every time).
     *
     * @param  array<string, mixed>  $data
     */
    protected function api(string $method, string $uri, array $data = [], ?User $as = null): TestResponse
    {
        $this->app['auth']->forgetGuards();

        $headers = ['Accept' => 'application/json'];
        $user = $as ?? $this->owner;
        $headers['Authorization'] = 'Bearer '.$this->tokenFor($user);

        return $this->json($method, '/api/v1'.$uri, $data, $headers);
    }

    protected function guest(string $method, string $uri, array $data = []): TestResponse
    {
        $this->app['auth']->forgetGuards();

        return $this->json($method, '/api/v1'.$uri, $data, ['Accept' => 'application/json']);
    }
}
