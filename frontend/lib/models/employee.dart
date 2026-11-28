class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.joinedAt,
    required this.isActive,
    required this.yearsOfService,
    required this.hasMoreThanFiveYears,
    required this.isHighlighted,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final String department;
  final DateTime joinedAt;
  final bool isActive;
  final double yearsOfService;
  final bool hasMoreThanFiveYears;
  final bool isHighlighted;

  factory Employee.fromJson(Map<String, dynamic> json) {
    final joinedAt = DateTime.parse(json['joined_at'] as String);
    final isActive = json['is_active'] as bool? ?? true;
    final hasMoreThanFiveYears =
        json['has_more_than_five_years'] as bool? ??
        computeHasMoreThanFiveYears(joinedAt);
    final isHighlighted =
        json['is_highlighted'] as bool? ?? (isActive && hasMoreThanFiveYears);

    return Employee(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      department: json['department'] as String,
      joinedAt: joinedAt,
      isActive: isActive,
      yearsOfService:
          (json['years_of_service'] as num?)?.toDouble() ??
          computeYearsOfService(joinedAt),
      hasMoreThanFiveYears: hasMoreThanFiveYears,
      isHighlighted: isHighlighted,
    );
  }

  /// Strictly > 5 years: 5th anniversary must be strictly before today.
  static bool computeHasMoreThanFiveYears(DateTime joinedAt, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final fifthAnniversary = DateTime(
      joinedAt.year + 5,
      joinedAt.month,
      joinedAt.day,
    );
    return fifthAnniversary.isBefore(today);
  }

  static double computeYearsOfService(DateTime joinedAt, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final joined = DateTime(joinedAt.year, joinedAt.month, joinedAt.day);
    if (joined.isAfter(today)) return 0.0;
    final years = today.difference(joined).inDays / 365.25;
    return double.parse(years.toStringAsFixed(1));
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class EmployeeSummary {
  const EmployeeSummary({
    required this.total,
    required this.active,
    required this.highlighted,
  });

  final int total;
  final int active;
  final int highlighted;

  factory EmployeeSummary.fromJson(Map<String, dynamic> json) {
    return EmployeeSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 0,
      highlighted: (json['highlighted'] as num?)?.toInt() ?? 0,
    );
  }
}

class EmployeePageResult {
  const EmployeePageResult({
    required this.employees,
    required this.summary,
  });

  final List<Employee> employees;
  final EmployeeSummary summary;
}

class EmployeePayload {
  const EmployeePayload({
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.joinedAt,
    required this.isActive,
  });

  final String name;
  final String email;
  final String role;
  final String department;
  final DateTime joinedAt;
  final bool isActive;

  Map<String, dynamic> toJson() {
    final formattedDate =
        '${joinedAt.year.toString().padLeft(4, '0')}-'
        '${joinedAt.month.toString().padLeft(2, '0')}-'
        '${joinedAt.day.toString().padLeft(2, '0')}';

    return {
      'name': name.trim(),
      'email': email.trim(),
      'role': role.trim(),
      'department': department.trim(),
      'joined_at': formattedDate,
      'is_active': isActive,
    };
  }
}
