import 'package:employee_management/main.dart';
import 'package:employee_management/models/employee.dart';
import 'package:employee_management/repositories/employee_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockEmployeeRepository extends Mock implements EmployeeRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(EmployeeFilter.all);
  });

  group('Employee tenure calculation', () {
    test('strictly more than 5 years returns true only after 5th anniversary', () {
      final asOf = DateTime(2026, 11, 28);

      // 5 years + 1 day -> true
      expect(
        Employee.computeHasMoreThanFiveYears(
          DateTime(2021, 11, 27),
          asOf: asOf,
        ),
        isTrue,
      );

      // Exactly 5 years -> false (not strictly > 5 years)
      expect(
        Employee.computeHasMoreThanFiveYears(
          DateTime(2021, 11, 28),
          asOf: asOf,
        ),
        isFalse,
      );

      // 3 years -> false
      expect(
        Employee.computeHasMoreThanFiveYears(
          DateTime(2023, 11, 28),
          asOf: asOf,
        ),
        isFalse,
      );
    });
  });

  group('EmployeeListPage widget tests', () {
    late MockEmployeeRepository mockRepository;

    setUp(() {
      mockRepository = MockEmployeeRepository();
    });

    testWidgets(
      'highlights active employees with > 5 years in green and omits others',
      (tester) async {
        final employees = [
          Employee(
            id: 1,
            name: 'Aarav Sharma',
            email: 'aarav@zylu.io',
            role: 'Principal Engineer',
            department: 'Engineering',
            joinedAt: DateTime(2019, 5, 1),
            isActive: true,
            yearsOfService: 7.6,
            hasMoreThanFiveYears: true,
            isHighlighted: true,
          ),
          Employee(
            id: 2,
            name: 'Vikram Patel',
            email: 'vikram@zylu.io',
            role: 'Architect',
            department: 'Engineering',
            joinedAt: DateTime(2018, 1, 10),
            isActive: false,
            yearsOfService: 8.9,
            hasMoreThanFiveYears: true,
            isHighlighted: false,
          ),
          Employee(
            id: 3,
            name: 'Meera Joshi',
            email: 'meera@zylu.io',
            role: 'Flutter Developer',
            department: 'Mobile',
            joinedAt: DateTime(2024, 3, 1),
            isActive: true,
            yearsOfService: 2.7,
            hasMoreThanFiveYears: false,
            isHighlighted: false,
          ),
        ];

        when(
          () => mockRepository.fetchEmployees(
            search: any(named: 'search'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer(
          (_) async => EmployeePageResult(
            employees: employees,
            summary: const EmployeeSummary(
              total: 3,
              active: 2,
              highlighted: 1,
            ),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              employeeRepositoryProvider.overrideWithValue(mockRepository),
            ],
            child: const EmployeeManagementApp(),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Aarav Sharma'), findsOneWidget);
        expect(find.text('Vikram Patel'), findsOneWidget);

        // Only 1 card badge for 5+ Yrs Active (the summary header also has '5+ Yrs Active')
        final highlightedCard = tester.widget<Card>(
          find.byKey(const ValueKey('employee-card-1')),
        );
        expect(highlightedCard.color, Colors.green.shade50);

        final inactiveVeteranCard = tester.widget<Card>(
          find.byKey(const ValueKey('employee-card-2')),
        );
        expect(inactiveVeteranCard.color, isNot(Colors.green.shade50));

        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(find.text('Meera Joshi'), findsOneWidget);
        final recentActiveCard = tester.widget<Card>(
          find.byKey(const ValueKey('employee-card-3')),
        );
        expect(recentActiveCard.color, isNot(Colors.green.shade50));
      },
    );
  });
}
