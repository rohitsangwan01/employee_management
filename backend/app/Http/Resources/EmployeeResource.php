<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Employee */
class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $hasMoreThanFiveYears = $this->hasMoreThanFiveYears();

        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'role' => $this->role,
            'department' => $this->department,
            'joined_at' => $this->joined_at->format('Y-m-d'),
            'is_active' => $this->is_active,
            'years_of_service' => $this->yearsOfService(),
            'has_more_than_five_years' => $hasMoreThanFiveYears,
            'is_highlighted' => $this->is_active && $hasMoreThanFiveYears,
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
