<?php

namespace App\Http\Resources\V1;

use App\Models\Family;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Family
 */
class FamilyResource extends JsonResource
{
    private ?User $viewer = null;

    /**
     * The login the family is shown to (a member login sees only its own member).
     */
    public function for(?User $viewer): static
    {
        $this->viewer = $viewer;

        return $this;
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            // For a member login: only whether its own member is diabetic.
            'has_diabetic_member' => $this->viewer !== null ? $this->viewer->hasDiabeticMember() : $this->hasDiabeticMember(),
        ];
    }
}
