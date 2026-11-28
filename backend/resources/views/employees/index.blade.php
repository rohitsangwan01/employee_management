<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employee Directory — Laravel</title>
    <style>
        :root {
            --bg: #f6f8fa;
            --surface: #ffffff;
            --border: #e2e8f0;
            --text: #0f172a;
            --muted: #64748b;
            --primary: #0f766e;
            --green-bg: #ecfdf5;
            --green-border: #34d399;
            --green-text: #065f46;
            --green-badge: #047857;
            --gray-badge-bg: #f1f5f9;
            --gray-badge-text: #475569;
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: var(--bg);
            color: var(--text);
            padding: 32px 16px;
        }
        .container {
            max-width: 980px;
            margin: 0 auto;
        }
        header {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 20px;
        }
        h1 {
            margin: 0;
            font-size: 1.65rem;
        }
        .subtitle {
            margin: 4px 0 0;
            color: var(--muted);
            font-size: 0.92rem;
        }
        .stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 12px;
            margin-bottom: 18px;
        }
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 14px 16px;
        }
        .stat-card.highlight {
            background: var(--green-bg);
            border-color: var(--green-border);
        }
        .stat-label {
            font-size: 0.8rem;
            font-weight: 600;
            color: var(--muted);
        }
        .stat-value {
            font-size: 1.5rem;
            font-weight: 700;
            margin-top: 4px;
        }
        .stat-card.highlight .stat-value {
            color: var(--green-badge);
        }
        .toolbar {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 16px;
        }
        .toolbar input[type="text"] {
            flex: 1;
            min-width: 220px;
            padding: 10px 12px;
            border: 1px solid var(--border);
            border-radius: 10px;
            font-size: 0.95rem;
            background: var(--surface);
        }
        .toolbar select, .toolbar button {
            padding: 10px 14px;
            border: 1px solid var(--border);
            border-radius: 10px;
            font-size: 0.92rem;
            background: var(--surface);
            cursor: pointer;
        }
        .toolbar button.primary {
            background: var(--primary);
            color: #fff;
            border-color: var(--primary);
            font-weight: 600;
        }
        .table-wrap {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            overflow-x: auto;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
            font-size: 0.92rem;
        }
        th {
            padding: 12px 16px;
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: var(--muted);
            border-bottom: 1px solid var(--border);
            background: #f8fafc;
        }
        td {
            padding: 14px 16px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }
        tr:last-child td {
            border-bottom: none;
        }
        tr.is-highlighted {
            background: var(--green-bg);
        }
        tr.is-highlighted td:first-child {
            box-shadow: inset 4px 0 0 var(--green-border);
        }
        .name {
            font-weight: 600;
        }
        .email {
            font-size: 0.82rem;
            color: var(--muted);
        }
        .badge {
            display: inline-block;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 0.76rem;
            font-weight: 600;
        }
        .badge-active {
            background: #dcfce7;
            color: #166534;
        }
        .badge-inactive {
            background: var(--gray-badge-bg);
            color: var(--gray-badge-text);
        }
        .badge-veteran {
            background: var(--green-badge);
            color: #ffffff;
            margin-left: 6px;
        }
        .empty {
            text-align: center;
            padding: 36px 16px;
            color: var(--muted);
        }
        @media (max-width: 640px) {
            .stats { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="container">
    <header>
        <div>
            <h1>Employee Directory</h1>
            <p class="subtitle">
                Active employees with more than 5 years of service are highlighted in green.
            </p>
        </div>
        <a href="/api/employees" style="color: var(--primary); font-weight: 600; text-decoration: none; font-size: 0.9rem;">
            View JSON API &rarr;
        </a>
    </header>

    <section class="stats">
        <div class="stat-card">
            <div class="stat-label">Total Employees</div>
            <div class="stat-value">{{ $summary['total'] }}</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Active</div>
            <div class="stat-value">{{ $summary['active'] }}</div>
        </div>
        <div class="stat-card highlight">
            <div class="stat-label">5+ Years Active</div>
            <div class="stat-value">{{ $summary['highlighted'] }}</div>
        </div>
    </section>

    <form method="GET" action="/" class="toolbar">
        <input
            type="text"
            name="search"
            value="{{ $search }}"
            placeholder="Search by name, role, department, or email..."
        >
        <select name="status">
            <option value="" @selected($status === '')>All Statuses</option>
            <option value="active" @selected($status === 'active')>Active</option>
            <option value="highlighted" @selected($status === 'highlighted')>5+ Yrs Active</option>
            <option value="inactive" @selected($status === 'inactive')>Inactive</option>
        </select>
        <button type="submit" class="primary">Filter</button>
        @if ($search !== '' || $status !== '')
            <a href="/" style="padding: 10px 14px; text-decoration: none; color: var(--muted);">Reset</a>
        @endif
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Employee</th>
                    <th>Role &amp; Department</th>
                    <th>Joined</th>
                    <th>Tenure</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($employees as $employee)
                    @php
                        $highlighted = $employee->isHighlighted();
                    @endphp
                    <tr class="{{ $highlighted ? 'is-highlighted' : '' }}">
                        <td>
                            <div class="name">
                                {{ $employee->name }}
                                @if ($highlighted)
                                    <span class="badge badge-veteran">5+ Yrs Active</span>
                                @endif
                            </div>
                            <div class="email">{{ $employee->email }}</div>
                        </td>
                        <td>
                            <div>{{ $employee->role }}</div>
                            <div class="email">{{ $employee->department }}</div>
                        </td>
                        <td>{{ $employee->joined_at->format('Y-m-d') }}</td>
                        <td>{{ $employee->yearsOfService() }} yrs</td>
                        <td>
                            <span class="badge {{ $employee->is_active ? 'badge-active' : 'badge-inactive' }}">
                                {{ $employee->is_active ? 'Active' : 'Inactive' }}
                            </span>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="5" class="empty">No employees match your filter.</td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
