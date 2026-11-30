<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens;

    /** @use HasFactory<UserFactory> */
    use HasFactory;
    use Notifiable;

    public const ROLE_SUPER_ADMIN = 'super_admin';

    /** Company staff: sees everything, may create families and boxes, never edits or deletes. */
    public const ROLE_ADMIN = 'admin';

    public const ROLE_FAMILY_OWNER = 'family_owner';

    public const ROLE_FAMILY_USER = 'family_user';

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
        'family_id',
        'member_id',
        'active',
        'must_change_password',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'active' => 'boolean',
            'must_change_password' => 'boolean',
            'member_id' => 'integer',
        ];
    }

    public function family(): BelongsTo
    {
        return $this->belongsTo(Family::class);
    }

    /**
     * The one member a member login is limited to (null for the owner and whole-family logins).
     */
    public function member(): BelongsTo
    {
        return $this->belongsTo(Member::class);
    }

    public function activityLogs(): HasMany
    {
        return $this->hasMany(ActivityLog::class);
    }

    public function isSuperAdmin(): bool
    {
        return $this->role === self::ROLE_SUPER_ADMIN;
    }

    public function isAdmin(): bool
    {
        return $this->role === self::ROLE_ADMIN;
    }

    /**
     * Company login: super admin or admin.
     */
    public function isCompany(): bool
    {
        return $this->isSuperAdmin() || $this->isAdmin();
    }

    public function isFamilyOwner(): bool
    {
        return $this->role === self::ROLE_FAMILY_OWNER;
    }

    public function isFamilyUser(): bool
    {
        return $this->role === self::ROLE_FAMILY_USER;
    }

    /**
     * True for family_owner and family_user (anyone who belongs to a family).
     */
    public function isFamilyMember(): bool
    {
        return $this->isFamilyOwner() || $this->isFamilyUser();
    }

    /**
     * Where this user lands after login: /admin for the company, /dashboard for families.
     */
    public function homeUrl(): string
    {
        return $this->isCompany() ? route('admin.dashboard') : route('dashboard');
    }

    // ------------------------------------------------------------------ who sees what (Phase 18)

    /**
     * The family whose data this login works with. Company logins have none: they never see family data.
     */
    public function currentFamilyId(): ?int
    {
        return $this->isFamilyMember() && $this->family_id !== null ? (int) $this->family_id : null;
    }

    public function currentFamily(): ?Family
    {
        return $this->isFamilyMember() ? $this->family : null;
    }

    /**
     * May open the family pages: only logins of a family (never company logins).
     */
    public function canUseFamilyArea(): bool
    {
        return $this->isFamilyMember();
    }

    /**
     * The one member this login is limited to, or null when it sees the whole family.
     */
    public function memberId(): ?int
    {
        return $this->isFamilyUser() && $this->member_id !== null ? (int) $this->member_id : null;
    }

    public function isMemberLogin(): bool
    {
        return $this->memberId() !== null;
    }

    /**
     * Owner-only things in a family (logins, removing members, taking boxes away).
     */
    public function hasOwnerRights(): bool
    {
        return $this->isFamilyOwner();
    }

    /**
     * Whether any member this login may see is diabetic (a member login: only its own member).
     */
    public function hasDiabeticMember(): bool
    {
        return Member::query()->visibleTo($this)->where('type', Member::TYPE_DIABETIC)->exists();
    }

    /**
     * Whether this login may see the given member (same family, and the own member for a member login).
     */
    public function canSeeMember(Member|int|null $member, ?int $familyId = null): bool
    {
        if ($member === null) {
            return false;
        }
        $memberId = $member instanceof Member ? $member->id : $member;
        $familyId ??= $member instanceof Member ? $member->family_id : Member::familyIdOf($memberId);

        if ($familyId === null || $this->currentFamilyId() === null || (int) $familyId !== $this->currentFamilyId()) {
            return false;
        }

        return $this->memberId() === null || $this->memberId() === (int) $memberId;
    }
}
