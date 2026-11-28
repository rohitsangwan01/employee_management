<?php

use App\Models\Employee;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/', function (Request $request) {
    $search = trim((string) $request->query('search', ''));
    $status = (string) $request->query('status', '');

    $query = Employee::query();

    if ($search !== '') {
        $query->where(function ($q) use ($search) {
            $q->where('name', 'like', "%{$search}%")
                ->orWhere('email', 'like', "%{$search}%")
                ->orWhere('role', 'like', "%{$search}%")
                ->orWhere('department', 'like', "%{$search}%");
        });
    }

    if ($status === 'active') {
        $query->where('is_active', true);
    } elseif ($status === 'inactive') {
        $query->where('is_active', false);
    } elseif ($status === 'highlighted') {
        $cutoff = now()->startOfDay()->subYears(5)->toDateString();
        $query->where('is_active', true)->whereDate('joined_at', '<', $cutoff);
    }

    $employees = $query->orderBy('name')->get();
    $allEmployees = Employee::query()->get(['id', 'is_active', 'joined_at']);

    return view('employees.index', [
        'employees' => $employees,
        'search' => $search,
        'status' => $status,
        'summary' => [
            'total' => $allEmployees->count(),
            'active' => $allEmployees->where('is_active', true)->count(),
            'highlighted' => $allEmployees->filter(fn (Employee $e) => $e->isHighlighted())->count(),
        ],
    ]);
});
