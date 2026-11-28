<?php

namespace Tests\Feature;

use App\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_it_lists_employees_and_computes_highlight_flag_correctly(): void
    {
        // Active + > 5 years => highlighted
        $veteranActive = Employee::create([
            'name' => 'Veteran Active',
            'email' => 'veteran.active@example.com',
            'role' => 'Lead Engineer',
            'department' => 'Engineering',
            'joined_at' => now()->subYears(5)->subDay()->toDateString(),
            'is_active' => true,
        ]);

        // Active + exactly 5 years => NOT highlighted (strictly > 5 years)
        $exactFiveYears = Employee::create([
            'name' => 'Exact Five',
            'email' => 'exact.five@example.com',
            'role' => 'Designer',
            'department' => 'Design',
            'joined_at' => now()->subYears(5)->toDateString(),
            'is_active' => true,
        ]);

        // Inactive + > 5 years => NOT highlighted
        $veteranInactive = Employee::create([
            'name' => 'Veteran Inactive',
            'email' => 'veteran.inactive@example.com',
            'role' => 'Architect',
            'department' => 'Engineering',
            'joined_at' => now()->subYears(7)->toDateString(),
            'is_active' => false,
        ]);

        // Active + < 5 years => NOT highlighted
        $recentActive = Employee::create([
            'name' => 'Recent Active',
            'email' => 'recent.active@example.com',
            'role' => 'Developer',
            'department' => 'Engineering',
            'joined_at' => now()->subYears(2)->toDateString(),
            'is_active' => true,
        ]);

        $response = $this->getJson('/api/employees');

        $response->assertOk()
            ->assertJsonPath('meta.total', 4)
            ->assertJsonPath('meta.active', 3)
            ->assertJsonPath('meta.highlighted', 1);

        $items = collect($response->json('data'))->keyBy('id');

        $this->assertTrue($items[$veteranActive->id]['is_highlighted']);
        $this->assertFalse($items[$exactFiveYears->id]['is_highlighted']);
        $this->assertFalse($items[$veteranInactive->id]['is_highlighted']);
        $this->assertFalse($items[$recentActive->id]['is_highlighted']);
    }

    public function test_it_filters_by_search_and_status(): void
    {
        Employee::create([
            'name' => 'Alice Morgan',
            'email' => 'alice@example.com',
            'role' => 'Manager',
            'department' => 'Product',
            'joined_at' => now()->subYears(6)->toDateString(),
            'is_active' => true,
        ]);

        Employee::create([
            'name' => 'Bob Vance',
            'email' => 'bob@example.com',
            'role' => 'Analyst',
            'department' => 'Finance',
            'joined_at' => now()->subYears(2)->toDateString(),
            'is_active' => false,
        ]);

        $this->getJson('/api/employees?search=Alice')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Alice Morgan');

        $this->getJson('/api/employees?status=highlighted')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Alice Morgan');

        $this->getJson('/api/employees?status=inactive')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Bob Vance');
    }

    public function test_it_creates_updates_and_deletes_an_employee(): void
    {
        $createResponse = $this->postJson('/api/employees', [
            'name' => 'Clara Oswald',
            'email' => 'clara@example.com',
            'role' => 'QA Engineer',
            'department' => 'Quality Assurance',
            'joined_at' => now()->subYears(6)->toDateString(),
            'is_active' => true,
        ]);

        $createResponse->assertCreated()
            ->assertJsonPath('data.name', 'Clara Oswald')
            ->assertJsonPath('data.is_highlighted', true);

        $id = $createResponse->json('data.id');

        // Toggle inactive -> highlight becomes false
        $this->patchJson("/api/employees/{$id}", ['is_active' => false])
            ->assertOk()
            ->assertJsonPath('data.is_active', false)
            ->assertJsonPath('data.is_highlighted', false);

        $this->deleteJson("/api/employees/{$id}")
            ->assertOk();

        $this->assertDatabaseMissing('employees', ['id' => $id]);
    }

    public function test_it_validates_employee_input(): void
    {
        $this->postJson('/api/employees', [
            'name' => '',
            'email' => 'not-an-email',
            'joined_at' => now()->addDay()->toDateString(),
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'email', 'role', 'department', 'joined_at']);
    }

    public function test_web_route_renders_employee_directory_with_green_highlight(): void
    {
        Employee::create([
            'name' => 'Aarav Sharma',
            'email' => 'aarav@example.com',
            'role' => 'Principal Engineer',
            'department' => 'Engineering',
            'joined_at' => now()->subYears(6)->toDateString(),
            'is_active' => true,
        ]);

        $this->get('/')
            ->assertOk()
            ->assertSee('Aarav Sharma')
            ->assertSee('is-highlighted')
            ->assertSee('5+ Yrs Active');
    }
}
