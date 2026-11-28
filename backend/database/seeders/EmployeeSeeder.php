<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        $employees = [
            [
                'name' => 'Aarav Sharma',
                'email' => 'aarav.sharma@zylu.io',
                'role' => 'Principal Software Engineer',
                'department' => 'Engineering',
                'joined_at' => now()->subYears(7)->subMonths(4)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Priya Nair',
                'email' => 'priya.nair@zylu.io',
                'role' => 'Engineering Manager',
                'department' => 'Engineering',
                'joined_at' => now()->subYears(6)->subMonths(2)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Rohan Mehta',
                'email' => 'rohan.mehta@zylu.io',
                'role' => 'Staff Product Designer',
                'department' => 'Design',
                'joined_at' => now()->subYears(5)->subDays(15)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Ananya Iyer',
                'email' => 'ananya.iyer@zylu.io',
                'role' => 'Senior QA Lead',
                'department' => 'Quality Assurance',
                'joined_at' => now()->subYears(8)->subMonths(1)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Vikram Patel',
                'email' => 'vikram.patel@zylu.io',
                'role' => 'Solutions Architect',
                'department' => 'Engineering',
                'joined_at' => now()->subYears(7)->toDateString(),
                'is_active' => false, // > 5 years but inactive -> NOT highlighted
            ],
            [
                'name' => 'Sneha Kulkarni',
                'email' => 'sneha.kulkarni@zylu.io',
                'role' => 'Product Manager',
                'department' => 'Product',
                'joined_at' => now()->subYears(5)->toDateString(), // Exactly 5 years -> NOT > 5 years
                'is_active' => true,
            ],
            [
                'name' => 'Kabir Verma',
                'email' => 'kabir.verma@zylu.io',
                'role' => 'Backend Developer',
                'department' => 'Engineering',
                'joined_at' => now()->subYears(3)->subMonths(5)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Meera Joshi',
                'email' => 'meera.joshi@zylu.io',
                'role' => 'Flutter Developer',
                'department' => 'Mobile',
                'joined_at' => now()->subYears(2)->subMonths(8)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Siddharth Rao',
                'email' => 'siddharth.rao@zylu.io',
                'role' => 'DevOps Engineer',
                'department' => 'Infrastructure',
                'joined_at' => now()->subMonths(10)->toDateString(),
                'is_active' => true,
            ],
            [
                'name' => 'Neha Gupta',
                'email' => 'neha.gupta@zylu.io',
                'role' => 'HR Business Partner',
                'department' => 'People Ops',
                'joined_at' => now()->subYears(2)->toDateString(),
                'is_active' => false,
            ],
        ];

        foreach ($employees as $employee) {
            Employee::updateOrCreate(
                ['email' => $employee['email']],
                $employee
            );
        }
    }
}
