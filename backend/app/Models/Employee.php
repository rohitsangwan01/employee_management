<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;

class Employee extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'email',
        'role',
        'department',
        'joined_at',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'joined_at' => 'date:Y-m-d',
            'is_active' => 'boolean',
        ];
    }

    /**
     * Approximate years of service rounded to 1 decimal place.
     */
    public function yearsOfService(?Carbon $asOf = null): float
    {
        $reference = ($asOf ?? now())->copy()->startOfDay();
        $joined = $this->joined_at->copy()->startOfDay();

        if ($joined->greaterThan($reference)) {
            return 0.0;
        }

        return round($joined->diffInDays($reference) / 365.25, 1);
    }

    /**
     * Returns true when the employee has completed strictly more than 5 years.
     */
    public function hasMoreThanFiveYears(?Carbon $asOf = null): bool
    {
        $reference = ($asOf ?? now())->copy()->startOfDay();

        return $this->joined_at->copy()->startOfDay()->addYears(5)->lt($reference);
    }

    /**
     * Employees who are active AND have completed more than 5 years are highlighted in green.
     */
    public function isHighlighted(?Carbon $asOf = null): bool
    {
        return $this->is_active && $this->hasMoreThanFiveYears($asOf);
    }
}
